import 'dart:math' as math;

import '../../../models/claim.dart';
import '../../../models/crusher_result.dart';
import '../../../services/knowledge_service.dart';
import '../../../services/search_service.dart';

/// Abstraction for claim retrieval: FTS + local embedding overlap today;
/// swap in Vectorize/pgvector via [VectorClaimRetrievalBackend] when ready.
abstract class ClaimRetrievalBackend {
  Future<List<RetrievalHit>> retrieve(String query, {int limit = 8});
}

/// SQLite FTS5 + fuzzy fallback (production path).
class FtsClaimRetrievalBackend implements ClaimRetrievalBackend {
  FtsClaimRetrievalBackend(this._search);

  final SearchService _search;

  @override
  Future<List<RetrievalHit>> retrieve(String query, {int limit = 8}) async {
    final claims = await _search.search(query);
    return claims
        .take(limit)
        .toList()
        .asMap()
        .entries
        .map(
          (e) => RetrievalHit(
            claimId: e.value.id,
            score: 1.0 - (e.key * 0.08),
            method: RetrievalMethod.fts,
            rank: e.key,
          ),
        )
        .toList();
  }
}

/// Local token overlap on [Claim.ragText]. Bridge until cloud vectors ship.
class EmbeddingOverlapRetrievalBackend implements ClaimRetrievalBackend {
  EmbeddingOverlapRetrievalBackend(this._knowledge);

  final KnowledgeService _knowledge;
  List<Claim>? _claims;

  @override
  Future<List<RetrievalHit>> retrieve(String query, {int limit = 8}) async {
    _claims ??= await _knowledge.getClaims();
    final terms = _tokenize(query);
    if (terms.isEmpty) return const [];

    final scored = <RetrievalHit>[];
    for (final claim in _claims!) {
      final corpus = _tokenize(
        '${claim.ragText} ${claim.socialistClaimText} ${claim.title}',
      );
      if (corpus.isEmpty) continue;

      var overlap = 0;
      for (final t in terms) {
        if (corpus.contains(t)) overlap++;
      }
      if (overlap == 0) continue;

      final score = overlap / terms.length;
      scored.add(
        RetrievalHit(
          claimId: claim.id,
          score: score.clamp(0, 1),
          method: RetrievalMethod.embedding,
          rank: 0,
        ),
      );
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored
        .take(limit)
        .toList()
        .asMap()
        .entries
        .map(
          (e) => RetrievalHit(
            claimId: e.value.claimId,
            score: e.value.score,
            method: e.value.method,
            rank: e.key,
          ),
        )
        .toList();
  }

  Set<String> _tokenize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s\$]'), ' ')
        .split(RegExp(r'\s+'))
        .where((t) => t.length > 2)
        .toSet();
  }
}

/// Offline local-vector retrieval via hashed bag-of-words + cosine similarity.
///
/// Bridges to future cloud Vectorize/pgvector: same interface; set [enabled]
/// and swap implementation without touching hybrid merge or UI.
class VectorClaimRetrievalBackend implements ClaimRetrievalBackend {
  VectorClaimRetrievalBackend({
    required KnowledgeService knowledge,
    this.enabled = true,
    this.dimensions = 256,
  }) : _knowledge = knowledge;

  final KnowledgeService _knowledge;
  final bool enabled;
  final int dimensions;

  List<Claim>? _claims;
  final Map<String, List<double>> _vectorCache = {};

  @override
  Future<List<RetrievalHit>> retrieve(String query, {int limit = 8}) async {
    if (!enabled) return const [];
    _claims ??= await _knowledge.getClaims();
    final qVec = _embed(query);
    if (_l2(qVec) < 1e-9) return const [];

    final scored = <RetrievalHit>[];
    for (final claim in _claims!) {
      final cVec = _vectorCache.putIfAbsent(
        claim.id,
        () => _embed(
          '${claim.ragText} ${claim.socialistClaimText} ${claim.title} '
          '${claim.tags.join(' ')} ${claim.executiveSummary}',
        ),
      );
      final sim = _cosine(qVec, cVec);
      if (sim < 0.08) continue;
      scored.add(
        RetrievalHit(
          claimId: claim.id,
          score: sim.clamp(0, 1),
          method: RetrievalMethod.vector,
          rank: 0,
        ),
      );
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored
        .take(limit)
        .toList()
        .asMap()
        .entries
        .map(
          (e) => RetrievalHit(
            claimId: e.value.claimId,
            score: e.value.score,
            method: RetrievalMethod.vector,
            rank: e.key,
          ),
        )
        .toList();
  }

  List<double> _embed(String text) {
    final vec = List<double>.filled(dimensions, 0);
    final tokens = text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((t) => t.length > 2);
    for (final t in tokens) {
      // Stable FNV-1a style hash → bucket + signed weight.
      var h = 2166136261;
      for (final c in t.codeUnits) {
        h ^= c;
        h = (h * 16777619) & 0x7fffffff;
      }
      final idx = h % dimensions;
      final sign = (h & 1) == 0 ? 1.0 : -1.0;
      // Sublinear TF-style boost for length.
      vec[idx] += sign * (1.0 + (t.length > 6 ? 0.15 : 0));
    }
    // L2 normalize for cosine.
    final n = _l2(vec);
    if (n < 1e-9) return vec;
    for (var i = 0; i < vec.length; i++) {
      vec[i] /= n;
    }
    return vec;
  }

  double _l2(List<double> v) {
    var s = 0.0;
    for (final x in v) {
      s += x * x;
    }
    return s > 0 ? math.sqrt(s) : 0;
  }

  double _cosine(List<double> a, List<double> b) {
    var dot = 0.0;
    for (var i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
    }
    return dot;
  }
}

/// Merges FTS + embedding overlap + optional cloud vector hits.
class HybridClaimRetrievalBackend implements ClaimRetrievalBackend {
  HybridClaimRetrievalBackend({
    required this._fts,
    required this._embedding,
    this._vector,
  });

  final ClaimRetrievalBackend _fts;
  final ClaimRetrievalBackend _embedding;
  final ClaimRetrievalBackend? _vector;

  @override
  Future<List<RetrievalHit>> retrieve(String query, {int limit = 8}) async {
    final merged = <String, RetrievalHit>{};

    void absorb(List<RetrievalHit> hits, double weight) {
      for (final h in hits) {
        final existing = merged[h.claimId];
        final blended = (h.score * weight) + (existing?.score ?? 0);
        merged[h.claimId] = RetrievalHit(
          claimId: h.claimId,
          score: blended,
          method: existing?.method ?? h.method,
          rank: h.rank,
        );
      }
    }

    if (_vector != null) {
      absorb(await _vector.retrieve(query, limit: limit), 1.2);
    }
    absorb(await _fts.retrieve(query, limit: limit), 1.0);
    absorb(await _embedding.retrieve(query, limit: limit), 0.85);

    final list = merged.values.toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    return list.take(limit).toList();
  }
}

/// Re-ranks retrieval hits against input analysis signals.
class ClaimRanker {
  static const _phraseClaimBoosts = <String, List<String>>{
    'exploit': ['exploitation-marx', 'profit-is-theft', 'wage-labor-voluntary-contract'],
    'working class': ['exploitation-marx', 'profit-is-theft'],
    'profit is theft': ['profit-is-theft'],
    'billionaire': ['billionaires-shouldnt-exist', 'fed-scf-wealth-share'],
    'nordic': ['nordic-socialist', 'nordic-capitalist'],
    'sweden': ['nordic-socialist', 'sweden-no-statutory-minimum-wage'],
    'venezuela': ['venezuela-sanctions'],
    'sanctions': ['venezuela-sanctions'],
    'minimum wage': ['minimum-wage-no-harm', 'minimum-wage-entry'],
    'rent control': ['rent-control-helps', 'rent-control-2020s-evidence', 'rent-freeze-solves-city-housing'],
    'rent freeze': ['rent-freeze-solves-city-housing', 'rent-control-helps', 'housing-must-be-decommodified'],
    'healthcare': ['healthcare-right', 'healthcare-cost', 'singapore-healthcare-hsa', 'medicare-for-all-pays-for-itself'],
    'medicare': ['healthcare-right', 'medicare-for-all-pays-for-itself', 'medicare-price-controls-shortage'],
    'medicare for all': ['medicare-for-all-pays-for-itself', 'healthcare-right', 'healthcare-cost'],
    'single payer': ['medicare-for-all-pays-for-itself', 'healthcare-right'],
    'mobility': ['intergenerational-mobility-chetty', 'mobility-dead'],
    'american dream': ['intergenerational-mobility-chetty'],
    'inequality': ['wealth-inequality-broken', 'gini-misused'],
    'gini': ['gini-misused'],
    'real socialism': ['ussr-not-real-socialism'],
    'not real socialism': ['ussr-not-real-socialism', 'cambodia-ignored'],
    'planning': ['calculation-impossible', 'mises-bureaucratic-managemen', 'computers-solve-calculation'],
    'worker coop': ['economic-democracy', 'worker-coops-superior', 'mandatory-worker-ownership'],
    'constitution': ['constitution-limits', 'natural-rights'],
    'buyback': ['stock-buybacks-are-theft', 'ban-stock-buybacks'],
    'share repurchase': ['stock-buybacks-are-theft', 'ban-stock-buybacks'],
    'price gouging': ['price-gouging-bans-help-consumers', 'greedflation-price-controls'],
    'price-gouging': ['price-gouging-bans-help-consumers'],
    'nationalize': ['nationalize-critical-infrastructure'],
    'childcare': ['free-universal-childcare-right'],
    'decommodif': ['housing-must-be-decommodified', 'rent-freeze-solves-city-housing'],
    'corporate personhood': ['corporate-personhood-kills-democracy'],
    'worker ownership': ['mandatory-worker-ownership', 'economic-democracy'],
    'wealth tax': ['wealth-tax-justice', 'wealth-tax-europe-proves-it-works', 'billionaires-shouldnt-exist'],
    'gig economy': ['gig-economy-is-exploitation'],
    'misclassif': ['gig-economy-is-exploitation'],
    'big tech': ['break-up-big-tech-for-democracy'],
    'break up': ['break-up-big-tech-for-democracy'],
    'antitrust': ['break-up-big-tech-for-democracy', 'algorithmic-pricing-is-collusion'],
    'free college': ['free-college-is-a-right', 'student-debt-cancel-justice', 'education-free'],
    'tuition free': ['free-college-is-a-right'],
    'green new deal': ['green-new-deal-jobs-guarantee', 'industrial-policy-beats-markets'],
    'jobs guarantee': ['green-new-deal-jobs-guarantee'],
    'industrial policy': ['industrial-policy-beats-markets', 'industrial-policy-works', 'china-state-capitalism-works'],
    'algorithmic pricing': ['algorithmic-pricing-is-collusion', 'price-gouging-bans-help-consumers'],
    'surge pricing': ['algorithmic-pricing-is-collusion', 'price-gouging-bans-help-consumers'],
    'late stage': ['late-stage-capitalism-is-collapsing'],
    'late-stage': ['late-stage-capitalism-is-collapsing'],
    'greedflation': ['greedflation-price-controls'],
    'calculation problem': ['computers-solve-calculation', 'calculation-impossible'],
    'student loan': ['student-loan-pause-is-justice', 'student-debt-cancel-justice', 'free-college-is-a-right'],
    'loan pause': ['student-loan-pause-is-justice', 'student-debt-cancel-justice'],
    'public option': ['public-option-beats-markets', 'medicare-for-all-pays-for-itself', 'healthcare-right'],
    'dei': ['dei-mandates-are-justice'],
    'diversity equity': ['dei-mandates-are-justice'],
    'climate reparations': ['climate-reparations-owed', 'climate-capitalism-failed'],
    'grocery': ['grocery-price-controls-now', 'greedflation-price-controls', 'state-owned-grocery-stores'],
    'public housing': ['public-housing-only-solution', 'housing-must-be-decommodified', 'rent-freeze-solves-city-housing'],
    // Wave 4 high-intent (KB 3.14)
    'four-day': ['four-day-workweek-mandate'],
    'four day': ['four-day-workweek-mandate'],
    '32-hour': ['four-day-workweek-mandate'],
    '32 hour': ['four-day-workweek-mandate'],
    'workweek': ['four-day-workweek-mandate'],
    'private equity': ['ban-private-equity-housing', 'housing-must-be-decommodified'],
    'wall street landlord': ['ban-private-equity-housing'],
    'institutional investor': ['ban-private-equity-housing'],
    'credit card': ['cap-credit-card-interest', 'finance-parasitic'],
    'interest rate cap': ['cap-credit-card-interest'],
    'usury': ['cap-credit-card-interest'],
    'free transit': ['free-public-transit-right'],
    'free public transit': ['free-public-transit-right'],
    'zero fare': ['free-public-transit-right'],
    'ceo pay': ['executive-pay-ratio-cap', 'ceo-compensation-market'],
    'pay ratio': ['executive-pay-ratio-cap', 'ceo-compensation-market'],
    'executive pay': ['executive-pay-ratio-cap', 'ceo-compensation-market'],
    'public grocery': ['state-owned-grocery-stores', 'grocery-price-controls-now'],
    'state-owned grocery': ['state-owned-grocery-stores'],
    'food desert': ['state-owned-grocery-stores', 'grocery-price-controls-now'],
    'carbon allowance': ['personal-carbon-allowances', 'degrowth-is-moral'],
    'personal carbon': ['personal-carbon-allowances'],
    'carbon ration': ['personal-carbon-allowances'],
    'rent moratorium': ['nationwide-rent-moratorium', 'rent-freeze-solves-city-housing'],
    'eviction moratorium': ['nationwide-rent-moratorium', 'rent-freeze-solves-city-housing'],
    // Wave 5 high-intent (KB 3.15)
    'private equity hospital': ['ban-pe-from-hospitals'],
    'pe hospital': ['ban-pe-from-hospitals'],
    'hospital buyout': ['ban-pe-from-hospitals'],
    'insulin': ['insulin-price-cap-is-justice', 'healthcare-cost'],
    'insulin cap': ['insulin-price-cap-is-justice'],
    'drug price cap': ['insulin-price-cap-is-justice', 'healthcare-cost'],
    'vacancy tax': ['vacancy-tax-fills-homes', 'housing-must-be-decommodified'],
    'empty homes': ['vacancy-tax-fills-homes'],
    'empty home': ['vacancy-tax-fills-homes'],
    'postal banking': ['postal-banking-is-justice'],
    'postal bank': ['postal-banking-is-justice'],
    'public bank': ['public-bank-every-state', 'postal-banking-is-justice'],
    'sectoral bargaining': ['sectoral-bargaining-is-democracy', 'mandatory-worker-ownership'],
    'sectoral': ['sectoral-bargaining-is-democracy'],
    'right-to-work': ['repeal-right-to-work', 'sectoral-bargaining-is-democracy'],
    'right to work': ['repeal-right-to-work', 'sectoral-bargaining-is-democracy'],
    'nationalize ai': ['nationalize-ai-compute', 'ai-makes-socialism-inevitable'],
    'ai compute': ['nationalize-ai-compute', 'computers-solve-calculation'],
    'public utility ai': ['nationalize-ai-compute'],
    'baby bonds': ['baby-bonds-close-the-gap', 'wealth-inequality-broken'],
    'baby bond': ['baby-bonds-close-the-gap'],
    'short-term rental': ['ban-short-term-rentals', 'housing-must-be-decommodified'],
    'short term rental': ['ban-short-term-rentals'],
    'airbnb': ['ban-short-term-rentals', 'housing-must-be-decommodified'],
    'ban airbnb': ['ban-short-term-rentals'],
    'nationwide rent': ['nationwide-rent-moratorium', 'rent-freeze-solves-city-housing'],
    // Wave 6 high-intent (KB 3.16)
    'unrealized': ['tax-unrealized-gains-is-justice', 'wealth-tax-europe-proves-it-works'],
    'unrealized gain': ['tax-unrealized-gains-is-justice'],
    'paper gain': ['tax-unrealized-gains-is-justice', 'billionaires-shouldnt-exist'],
    'mark to market': ['tax-unrealized-gains-is-justice'],
    'mark-to-market': ['tax-unrealized-gains-is-justice'],
    'electricity price': ['cap-electricity-prices-now', 'greedflation-price-controls'],
    'cap electricity': ['cap-electricity-prices-now'],
    'electricity cap': ['cap-electricity-prices-now'],
    'rate freeze': ['cap-electricity-prices-now', 'rent-freeze-solves-city-housing'],
    'windfall': ['windfall-profits-tax-oil', 'greedflation-price-controls'],
    'windfall profit': ['windfall-profits-tax-oil'],
    'oil super': ['windfall-profits-tax-oil'],
    'data center': ['tax-pause-ai-data-centers', 'nationalize-ai-compute'],
    'data-center': ['tax-pause-ai-data-centers'],
    'ai data': ['tax-pause-ai-data-centers', 'nationalize-ai-compute'],
    'public power': ['public-power-is-justice', 'nationalize-critical-infrastructure'],
    'municipalize': ['public-power-is-justice'],
    'municipal power': ['public-power-is-justice'],
    'investor-owned utilit': ['public-power-is-justice'],
    'financial transaction': ['financial-transaction-tax-justice'],
    'transaction tax': ['financial-transaction-tax-justice'],
    'tax every trade': ['financial-transaction-tax-justice'],
    'robin hood tax': ['financial-transaction-tax-justice'],
    'inherited wealth': ['abolish-inherited-wealth', 'billionaires-shouldnt-exist'],
    'inheritance': ['abolish-inherited-wealth'],
    'estate tax': ['abolish-inherited-wealth'],
    '100 percent estate': ['abolish-inherited-wealth'],
    '25 dollar': ['twenty-five-dollar-minimum-wage', 'minimum-wage-no-harm'],
    r'$25': ['twenty-five-dollar-minimum-wage', 'minimum-wage-no-harm'],
    'twenty-five': ['twenty-five-dollar-minimum-wage'],
    'living wage': ['twenty-five-dollar-minimum-wage', 'minimum-wage-no-harm'],
    // Wave 7 high-intent (KB 3.17 Supply Desk)
    'lng': ['ban-lng-exports-until-cheap'],
    'lng export': ['ban-lng-exports-until-cheap'],
    'liquefied natural': ['ban-lng-exports-until-cheap'],
    'ban lng': ['ban-lng-exports-until-cheap'],
    'gas export': ['ban-lng-exports-until-cheap', 'no-new-oil-gas-leases'],
    'oil lease': ['no-new-oil-gas-leases'],
    'gas lease': ['no-new-oil-gas-leases'],
    'public land': ['no-new-oil-gas-leases'],
    'lease freeze': ['no-new-oil-gas-leases'],
    'blm lease': ['no-new-oil-gas-leases'],
    'private water': ['water-is-a-human-right-ban-private', 'public-power-is-justice'],
    'water is a human right': ['water-is-a-human-right-ban-private'],
    'water utility': ['water-is-a-human-right-ban-private'],
    'municipalize water': ['water-is-a-human-right-ban-private'],
    'factory farm': ['ban-factory-farms-food-justice'],
    'cafo': ['ban-factory-farms-food-justice'],
    'cafos': ['ban-factory-farms-food-justice'],
    'animal feeding': ['ban-factory-farms-food-justice'],
    'freight rail': ['nationalize-freight-rail', 'nationalize-critical-infrastructure'],
    'nationalize rail': ['nationalize-freight-rail'],
    'class i': ['nationalize-freight-rail'],
    'class 1 railroad': ['nationalize-freight-rail'],
    'foreign farmland': ['ban-foreign-farmland'],
    'foreign farm': ['ban-foreign-farmland'],
    'afida': ['ban-foreign-farmland'],
    'farmland': ['ban-foreign-farmland', 'ban-factory-farms-food-justice'],
    'food export': ['ban-food-exports-until-cheap', 'grocery-price-controls-now'],
    'ban food export': ['ban-food-exports-until-cheap'],
    'agricultural export': ['ban-food-exports-until-cheap'],
    'grain export': ['ban-food-exports-until-cheap'],
    'municipal broadband': ['municipal-broadband-only'],
    'public broadband': ['municipal-broadband-only'],
    'public utility broadband': ['municipal-broadband-only'],
    'private isp': ['municipal-broadband-only'],
    'municipalize internet': ['municipal-broadband-only'],
    // Wave 8 high-intent (KB 3.18 Household Capture)
    'cancel all federal student': ['cancel-all-student-debt', 'student-loan-pause-is-justice'],
    'cancel student debt': ['cancel-all-student-debt', 'student-loan-pause-is-justice'],
    'wipe student loan': ['cancel-all-student-debt'],
    'student loan book': ['cancel-all-student-debt'],
    'junk fee': ['ban-junk-fees-is-justice'],
    'junk fees': ['ban-junk-fees-is-justice'],
    'advertised number': ['ban-junk-fees-is-justice'],
    'surprise add-on': ['ban-junk-fees-is-justice'],
    'public childcare': ['universal-public-childcare'],
    'free public utility like kindergarten': ['universal-public-childcare'],
    'childcare a free': ['universal-public-childcare'],
    'private prison': ['ban-private-prisons'],
    'private prisons': ['ban-private-prisons'],
    'contractor beds': ['ban-private-prisons'],
    'congress from trading': ['ban-congress-stock-trading'],
    'members of congress': ['ban-congress-stock-trading'],
    'stock trading': ['ban-congress-stock-trading'],
    'payday loan': ['ban-payday-loans', 'cap-credit-card-interest'],
    'payday loans': ['ban-payday-loans'],
    'triple-digit apr': ['ban-payday-loans'],
    'medical debt': ['forgive-all-medical-debt', 'insulin-price-cap-is-justice'],
    'hospital bills': ['forgive-all-medical-debt'],
    'collections industry': ['forgive-all-medical-debt'],
    'stock buyback': ['ban-stock-buybacks', 'executive-pay-ratio-cap', 'stock-buybacks-are-theft'],
    'stock buybacks': ['ban-stock-buybacks', 'stock-buybacks-are-theft'],
    'juicing the ticker': ['ban-stock-buybacks'],
    // Wave 9 high-intent (KB 3.19 Planning Desk)
    'social wealth fund': ['social-wealth-fund-owns-the-market'],
    'slice of every large': ['social-wealth-fund-owns-the-market'],
    'resident dividend': ['social-wealth-fund-owns-the-market'],
    'federal job guarantee': ['federal-job-guarantee-last-resort'],
    'employer of last resort': ['federal-job-guarantee-last-resort'],
    'living-wage public job': ['federal-job-guarantee-last-resort'],
    'modern monetary theory': ['mmt-deficits-do-not-bind'],
    'currency issuer': ['mmt-deficits-do-not-bind'],
    'deficits do not': ['mmt-deficits-do-not-bind'],
    'spend first': ['mmt-deficits-do-not-bind'],
    'tariff wall': ['tariff-wall-rebuilds-wages'],
    'foreigners pay': ['tariff-wall-rebuilds-wages'],
    'broad tariff': ['tariff-wall-rebuilds-wages'],
    'national investment bank': ['national-investment-bank-picks-credit'],
    'allocate credit': ['national-investment-bank-picks-credit'],
    'public development bank': ['national-investment-bank-picks-credit'],
    'codetermination': ['codetermination-half-the-board'],
    'half the board': ['codetermination-half-the-board'],
    'worker directors': ['codetermination-half-the-board'],
    'vienna model': ['vienna-social-housing-is-the-model'],
    'limited-profit': ['vienna-social-housing-is-the-model'],
    'capital controls': ['capital-controls-make-wealth-taxes-stick'],
    'exit tax': ['capital-controls-make-wealth-taxes-stick'],
    'lock the fortunes': ['capital-controls-make-wealth-taxes-stick'],
    // Wave 10 high-intent (KB 3.20 Statute Desk)
    'pro act': ['pro-act-restores-organizing'],
    'h.r. 20': ['pro-act-restores-organizing'],
    'right to organize': ['pro-act-restores-organizing'],
    'section 14(b)': ['repeal-right-to-work'],
    'fair-share fees': ['repeal-right-to-work'],
    'bank of north dakota': ['public-bank-every-state'],
    'public bank in every': ['public-bank-every-state'],
    'household deposits': ['public-bank-every-state'],
    'debt ceiling': ['abolish-the-debt-ceiling'],
    'hostage crisis': ['abolish-the-debt-ceiling'],
    'bayh-dole': ['bayh-dole-march-in-sets-prices'],
    'march-in': ['bayh-dole-march-in-sets-prices'],
    'march in': ['bayh-dole-march-in-sets-prices'],
    'digital dollar': ['retail-cbdc-replaces-deposits'],
    'central bank digital': ['retail-cbdc-replaces-deposits'],
    'central-bank digital': ['retail-cbdc-replaces-deposits'],
    'inclusionary zoning': ['inclusionary-zoning-is-owed'],
    'below-market': ['inclusionary-zoning-is-owed'],
    'eviction ban': ['eviction-bans-are-housing-policy'],
    'cdc moratorium': ['eviction-bans-are-housing-policy'],
    'ban evictions': ['eviction-bans-are-housing-policy'],
    // Wave 11 high-intent (KB 3.21 Social Security Desk)
    'payroll tax cap': ['scrap-payroll-tax-cap'],
    'scrap the cap': ['scrap-payroll-tax-cap'],
    'taxable maximum': ['scrap-payroll-tax-cap'],
    'trust fund is a funded': ['trust-fund-is-a-vault'],
    'full faith and credit': ['trust-fund-is-a-vault'],
    'pay as you go': ['paygo-beats-private-savings'],
    'pay-as-you-go': ['paygo-beats-private-savings'],
    'workers per beneficiary': ['paygo-beats-private-savings'],
    'hike the payroll tax': ['payroll-tax-hike-free-fix'],
    'guarantee full benefits': ['payroll-tax-hike-free-fix'],
  };

  static List<MatchedClaimRef> rank({
    required List<RetrievalHit> hits,
    required Map<String, Claim> claimMap,
    required String input,
    required InputAnalysis analysis,
  }) {
    final lower = input.toLowerCase();
    final scored = <MatchedClaimRef>[];

    for (final hit in hits) {
      final claim = claimMap[hit.claimId];
      if (claim == null) continue;

      var score = hit.score;
      final socialist = claim.socialistClaimText.toLowerCase();

      for (final phrase in analysis.keyPhrases) {
        final p = phrase.toLowerCase();
        if (socialist.contains(p)) score += 0.14;
        if (claim.searchText.toLowerCase().contains(p)) score += 0.09;
      }
      if (analysis.detectedTopicIds.isNotEmpty) {
        if (topicFamilyMatches(claim, analysis.detectedTopicIds)) {
          score += 0.35;
        } else {
          score -= 0.3;
        }
      }

      if (lower.contains('exploit') && claim.topicId == 'profit-exploitation') {
        score += 0.25;
      }

      // Avoid housing claims hijacking generic labor-exploitation inputs.
      final housingIntent = lower.contains('rent') ||
          lower.contains('housing') ||
          lower.contains('landlord') ||
          lower.contains('zoning') ||
          lower.contains('eviction');
      if (!housingIntent &&
          (socialist.contains('housing') ||
              socialist.contains('landlord') ||
              socialist.contains('rent '))) {
        score -= 0.5;
      }

      for (final tag in claim.tags) {
        if (lower.contains(tag.toLowerCase())) score += 0.07;
      }

      var phraseBoosts = 0;
      for (final entry in _phraseClaimBoosts.entries) {
        if (lower.contains(entry.key) && entry.value.contains(claim.id)) {
          score += 0.28;
          phraseBoosts++;
        }
      }
      if (phraseBoosts >= 2) score += 0.2;

      // Token overlap between user input and steelmanned claim text.
      final inputTokens = lower.split(RegExp(r'\W+')).where((t) => t.length > 3);
      for (final token in inputTokens) {
        if (socialist.contains(token)) score += 0.04;
      }

      scored.add(
        MatchedClaimRef(claim: claim, score: score.clamp(0, 3), role: 'supporting'),
      );
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    if (scored.isNotEmpty) {
      scored[0] = MatchedClaimRef(
        claim: scored[0].claim,
        score: scored[0].score,
        role: 'primary',
      );
    }
    return scored.take(8).toList();
  }

  /// Parent analyzer ids (e.g. government-intervention) must match child
  /// claim.topicId (minimum-wage, household-capture) via [Claim.topicPath].
  static bool topicFamilyMatches(Claim claim, List<String> detectedTopicIds) {
    if (detectedTopicIds.isEmpty) return false;
    final tid = claim.topicId.toLowerCase();
    final pathParts = (claim.topicPath ?? '')
        .toLowerCase()
        .split('/')
        .where((p) => p.isNotEmpty)
        .toSet();
    for (final raw in detectedTopicIds) {
      final d = raw.toLowerCase();
      if (d.isEmpty) continue;
      if (tid == d) return true;
      if (pathParts.contains(d)) return true;
    }
    return false;
  }
}