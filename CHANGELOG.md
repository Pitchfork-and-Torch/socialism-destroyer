# Changelog

**Socialism Destroyer** (Liberty Argument Engine) - free, fully sourced claim-vs-counterclaim debate tool.

**Current knowledge base:** KB 3.21.0 (updated 2026-12-19)  
**Current app:** 2.9.1

**Live:** https://destroyer.jonbailey.xyz/  
**In-app:** Home intelligence strip or Sync panel -> **Changelog** (same data as this file).

Knowledge-base versions below are independent of the app version (see `pubspec.yaml`).

## Unreleased

**iOS / iPadOS App Store readiness**

- iOS: privacy manifest (`PrivacyInfo.xcprivacy`), `ITSAppUsesNonExemptEncryption = false`, speech-recognition and photo-library usage descriptions, `LSApplicationQueriesSchemes` for source links, minimum iOS 15, navy launch screen, Podfile for the remaining CocoaPods plugin, and an empty entitlements file (no sign-in or associated-domain capabilities are shipped)
- Voice input asks for microphone and speech permission only when the mic button is tapped, not on every launch
- Home app bar gains an About sheet with Privacy Policy, Support, source, and open-source licenses on every platform
- Website: `/privacy.html` and `/support.html` (App Store privacy and support URLs)
- CI: unsigned `flutter build ios --release --no-codesign` check on macOS
- Docs: `docs/APP_STORE_RELEASE.md` with paste-ready App Store Connect metadata and the archive/upload runbook
- Knowledge base stays 3.21.0

## 3.21.0 (2026-12-19)

**v3.21.0 - Social Security Desk**

- NEW: 4 high-intent Social Security claims (scrap the payroll-tax cap, the trust fund as a funded vault, pay-as-you-go versus savings, a payroll-tax hike to guarantee benefits)
- Topic Tree: Social Security child under Government Intervention
- Home High-Intent Debate Pack prepends 4 wave11 crush chips; claim counter 229
- Argument Crusher phrase boosts for the wage base, the trust fund, pay-as-you-go, and a payroll-tax increase
- Sources checked against IRS Topic 751, 42 U.S.C. 401, the SSA 2026 COLA fact sheet, and the 2026 OASDI Trustees Report
- App 2.9.1; 229 unique curated claims across 24 bundles; SEO/AEO/llms at KB 3.21.0

## 2.9.1 (2026-12-10)

**App 2.9.1 - Archive links and small accessibility fixes**

- Internet Archive links keep the real http(s) address, so Wayback opens the source instead of a percent-encoded path that misses
- The Wayback research control shows its "Search Internet Archive" tooltip
- Home sync control uses a small dot when a knowledge update is available, and the button name says so
- An empty daily-insight list no longer crashes the home card
- Web shell: skip link, and a clearer keyboard focus ring on the follow link
- Knowledge base stays 3.20.0

## 3.20.0 (2026-09-26)

**v3.20.0 - Statute Desk and ready post**

- NEW: 8 high-intent Statute Desk claims (PRO Act, right-to-work repeal, public bank in every state, abolish the debt ceiling, Bayh-Dole march-in, retail digital dollar, inclusionary zoning, eviction bans)
- Topic Tree: Statute & Public Money child under Government Intervention
- Home High-Intent Debate Pack prepends 8 wave10 crush chips; claim counter 225
- Argument Crusher phrase boosts for wave10 slogans
- Ready post: one-tap copy of a steelman-first post with the claim link, next to the Battle Card
- App 2.9.0; 225 unique curated claims across 23 bundles; SEO/AEO/llms at KB 3.20.0

## 3.19.0 (2026-09-21)

**v3.19.0 - Planning Desk and Hearing Brief**

- NEW: 8 high-intent Planning Desk claims (social wealth fund, federal job guarantee, spend-first deficits, tariff wall, national investment bank, half the board, Vienna housing, capital controls)
- Topic Tree: Planning, Credit & Ownership child under Government Intervention
- Home High-Intent Debate Pack prepends 8 wave9 crush chips; claim counter 217
- Argument Crusher phrase boosts for wave9 slogans
- Hearing Brief: one-tap copy of every crusher-matched claim, steelman first, in rank order
- App 2.8.0; 217 unique curated claims across 22 bundles; SEO/AEO/llms at KB 3.19.0

## 3.18.1 (2026-09-17)

**v3.18.1 - Ranker family match, FTS re-rank, sourced URLs**

- ClaimRanker topic-family match: parent analyzer ids (government-intervention) match child `topicId` via `topicPath`; off-family hits stay penalized
- ArgumentAnalyzer longest-keyword intent: "minimum wage" outranks exploitation "wage"; household-capture / energy / supply as first-class intents
- SearchService re-ranks FTS hits with the same phrase/tag precision as the fuzzy fallback
- Sourced URL repairs on wave8 + related student-debt claims: FSA portfolio, NCES Fast Facts, Treasury FBP, CFPB/FTC junk-fee pages, BJS Prisoners 2023, FDIC household survey, CFPB medical collections, SEC vacated buyback rule, BEA profits, Fed Z.1
- Mobile: X follow chip moves left so it does not cover Skip
- App stays 2.7.0; 209 unique curated claims across 21 bundles; SEO/AEO/llms at KB 3.18.1

## 3.18.0 (2026-09-05)

**v3.18.0 - Household Capture wave8**

- NEW: 8 high-intent Household Capture claims (cancel all student debt, junk-fee ban, public childcare, private-prison ban, Congress stock ban, payday ban, medical-debt wipe, stock-buyback ban)
- Topic Tree: Household Capture & Fees child under Government Intervention
- Home High-Intent Debate Pack prepends 8 wave8 crush chips; claim counter 209
- Argument Crusher phrase boosts for wave8 slogans
- App 2.7.0; 209 unique curated claims across 21 bundles; SEO/AEO/llms at KB 3.18.0

## 2.6.1 (2026-09-01)

**App honesty pass -- copy and version constants match the shipped engine**

- App 2.6.1; KB remains 3.17.0 (no new claims)
- `AppConstants.knowledgeBaseVersion` was still 3.1.1; now 3.17.0 to match the bundled manifest
- Onboarding and home hub no longer say 45+ / 160+ claims or 10 categories (201 unique claims, 11 topic families)
- Dropped slogan copy (Super-Based, Always updated, ultimate, American exceptionalism as a product claim, Three Weapons, Today's Based Insight)
- README encoding rot fixed; architecture and feature list match code (local search, on-device notes, stores not shipped)
- AEO / llms.txt: retrieval described as FTS on native, fuzzy + hashed bag-of-words on web; no cloud vector index

## 3.17.0 (2026-08-28)

**v3.17.0 - Supply Desk wave7**

- 8 new high-intent claims: ban LNG exports, freeze new oil/gas leases, ban private water utilities, ban factory farms, nationalize freight rail, ban foreign farmland, ban food exports, municipal broadband only
- Topic Tree: Supply, Trade & Infrastructure under Government Intervention
- Home High-Intent Debate Pack prepends 8 wave7 crush chips; counter shows 201 claims
- Argument Crusher phrase boosts for wave7 slogans
- App 2.6.0; 201 unique curated claims across 20 bundles; SEO/AEO/llms at KB 3.17.0

## 3.16.0 (2026-08-18)

**v3.16.0 - Affordability wave6 + citation/CSP repair**

- 8 new high-intent claims: tax unrealized gains, cap electricity prices, oil windfall tax, pause/tax AI data centers, municipalize the grid, financial transaction tax, abolish inherited wealth, $25 federal minimum wage
- Topic Tree: Energy & Utilities under Government Intervention
- Home High-Intent Debate Pack prepends 8 wave6 crush chips; counter shows 193 claims
- Argument Crusher phrase boosts for wave6 slogans
- Non-CBO government twins on remaining CBO-heavy claims; legacy UBI seed now has 2+ sources
- CSP allows hits.jonbailey.xyz so the visitor counter can fire
- App 2.5.0; 193 unique curated claims across 19 bundles; SEO/AEO/llms at KB 3.16.0

## 3.15.0 (2026-08-13)

**v3.15.0 - Battle Card arsenal + high-intent wave5**

- 8 new high-intent claims: ban PE from hospitals, nationwide insulin cap, vacancy tax, postal banking, sectoral bargaining, nationalize AI compute, baby bonds, ban short-term rentals
- Battle Card: tweet-ready 1200x630 steelman-first PNG on every claim detail toolbar
- Home High-Intent Debate Pack adds 8 wave5 crush chips; counter shows 185 claims
- Argument Crusher phrase boosts for wave5 slogans
- App 2.4.0; 185 unique curated claims across 18 bundles; SEO/AEO/llms at KB 3.15.0
- Repair: BLS food CPI factsheet 404s on grocery-cap claims now point at bls.gov/cpi/

## 3.14.0 (2026-08-08)

**v3.14.0 - Battle Brief arsenal + high-intent wave4**

- 8 new high-intent claims: four-day workweek mandate, ban PE from housing, credit-card APR cap, free public transit, CEO pay-ratio cap, state-owned grocery, personal carbon allowances, nationwide rent moratorium
- Battle Brief: one-tap copy of steelman-first compact dossier on every claim detail toolbar
- Home High-Intent Debate Pack adds 8 wave4 crush chips; counter shows 177 claims
- Argument Crusher phrase boosts for wave4 slogans
- A11y: gold focus/hover tokens for keyboard navigation
- App 2.3.0; 177 unique curated claims across 17 bundles; SEO/AEO/llms at KB 3.14.0

## 3.13.0 (2026-08-01)

**v3.13.0 - 6 new high-intent claims + primary-flow a11y**

- 6 new high-intent claims: student loan pause, public option, DEI mandates, climate reparations, grocery price controls, public housing only
- Home High-Intent Debate Pack adds Loan pause, DEI, and Grocery caps crush chips
- Argument Crusher phrase boosts for wave3 slogans (loan pause, public option, DEI, climate reparations, groceries, public housing)
- Accessibility: Topic Tree filters + claim count live region; Crusher loading/error announcements; Debate composer, send, and turn labels
- CBO bot-UA 403 mitigations: extra non-CBO government primaries on remaining thin cites
- App 2.2.2; 169 unique curated claims across 16 bundles; SEO/AEO/llms + sitemap (296 URLs) at KB 3.13.0

## 3.12.0 (2026-08-01)

**v3.12.0 - Stronger sources + smarter search**

- All 15 remaining under-sourced live claims now have at least 2 government/primary sources each
- Search precision: full-query phrase ranking on titles and steelman text
- Golden search tests for rent control, Nordic model, Medicare for All, and mobility
- Home a11y: Semantics on category chips and High-Intent Debate Pack
- Non-CBO alternate primaries where CBO URLs 403 under automated checks
- App 2.2.1; SEO/AEO/llms aligned to KB 3.12.0

## 3.11.0 (2026-08-01)

**v3.11.0 - High-intent arsenal + home Debate Pack**

- Home High-Intent Debate Pack: one-tap crush chips for live political slogans
- 10 new high-intent claims: Medicare for All, rent freezes, European wealth tax, green jobs guarantee, gig exploitation, Big Tech breakups, free college, algorithmic pricing, industrial policy, late-stage collapse
- Wired high_intent_2026 (7 claims) and pd_steelman_wave4 (8 public-domain steelmans)
- Crusher synonym and phrase maps tuned for 2026 debate language
- Fixed hard BLS 404s; enriched under-sourced PD steelmans to 2+ sources
- App 2.2.0; 163 unique claims across 15 bundles at KB 3.11.0

## 3.10.0 (2026-07-29)

**v3.10.0 - High-intent 2026 pack (bundled baseline)**

- 7 high-intent claims: buybacks, price-gouging bans, nationalization, universal childcare, housing decommodification, corporate personhood, mandatory worker ownership
- Each claim steelman-first with >=2 government/primary sources

## 3.9.0 (2026-07-26)

**v3.9.0 - Public-domain steelman wave 4**

- 8 PD steelman claims: Veblen, London Iron Heel, Sinclair Jungle, Paris Commune, Luxemburg reform, Lenin vanguard, Wells utopia, Stirner egoism
- Primary texts linked for offline library steelman reading

## 3.8.0 (2026-07-22)

**v3.8.0  -  Contemporary arguments + literature expansion**

- 15 new curated claims: greedflation, AI calculation, China state capitalism, wealth tax, student debt, Georgism, degrowth, misinfo ministries, industrial policy, AI-socialism, Oppenheimer state theory, Böhm-Bawerk LTV, soft despotism welfare, 2020s rent control, syndicalism steelman
- 9 new public-domain full texts: Henry George Progress and Poverty, Oppenheimer The State, Dewey Democracy and Education, Russell Proposed Roads to Freedom, Hunter Violence and the Labor Movement, Walling Socialism As It Is, Spargo Syndicalism, Böhm-Bawerk Close of Marx, Tocqueville Old Regime
- 5 catalog-only modern classics (external links): Hayek Road to Serfdom, Hazlitt Economics in One Lesson, Mises Socialism, Friedman Capitalism and Freedom, Rothbard Man Economy and State
- 28+ new claim↔book reading links across LTV, housing, speech, education, and calculation
- Library catalog 136 entries; bundled full texts 120; topics/manifest/changelog aligned to KB 3.8.0

## 3.7.1 (2026-07-14)

**v2.1  -  Library RAG, local vectors, drills, SEO/AEO, store prep**

- Offline library passage RAG in Debate Evidence Sidebar (claim links + windowed full texts)
- Enabled local vector retrieval (hashed bag-of-words cosine) in hybrid Crusher pipeline
- Timed debate drill playlists (5 curated playlists) with multi-round Challenge openings
- Shareable multi-turn debate image cards (PNG) + export menu
- Citation freshness automation: tools/check_citation_freshness.mjs
- Store submission checklist: docs/STORE-SUBMISSION.md
- SEO/AEO: Debate HowTo + FAQ, sitemap /debate, llms.txt 2.1.0, meta refresh
- UX optimize: non-blocking debate turn loading; app 2.1.0+5

## 3.7.0 (2026-07-14)

**v2.0  -  Debate Simulator + Semantic Argument Crusher 2.0**

- New first-class Debate Simulator (/debate): multi-turn Spar and Challenge modes
- Offline rebuttal scoring (evidence, specificity, fallacy discipline) with coaching feedback
- Live Evidence Sidebar: aggregated sources + matched claim deep links
- Full transcript export (Markdown + branded PDF); Hive multi-turn session store
- Crusher 2.0: Continue in Debate Simulator CTA; optional multi-turn LLM polish path
- Home hub card + Ctrl+5 desktop shortcut; deep links ?q=&mode=&claim=&topic=
- App version 2.0.0; docs ADR-004, DEBATE-SIMULATOR.md, analysis report

## 3.6.0 (2026-07-11)

**Audit pass  -  Spencer, Spooner, SEO/AEO, Crusher copy export**

- Added Herbert Spencer The Man Versus the State (PD essays, cleaned IA OCR)
- Added Lysander Spooner: No Treason VI, Trial by Jury, Letter to Cleveland, Unconstitutionality of Slavery (Project Gutenberg)
- Library catalog 122 / bundled full texts 111; claim↔book links +8
- Argument Crusher: one-click Copy Markdown + Copy Steelman
- Fixed meta encoding mojibake; aligned schema/FAQ/llms.txt book counts; added HowTo JSON-LD
- Sitemap regenerated (239 URLs); knowledge CDN KB 3.6.0

## 3.5.0 (2026-07-08)

**Public-domain library expansion  -  socialism steelman + liberty counters**

- Added ~55 public-domain full texts (catalog now 117, bundled full texts 106)
- Socialist/left primaries: Proudhon, Engels Condition & Origin of Family, Marx Critique PE / Value Price Profit / Poverty of Philosophy / Capital Vol I, Bebel, Kropotkin, Luxemburg, Goldman, Wilde, Spargo, La Monte, Mill on Socialism, Bellamy, Morris, More, Rousseau, Plekhanov, Lenin Imperialism, Engels Anti-Dühring
- Counter-arguments & liberty: Mallock Critical Examination of Socialism, Barker British Socialism, Belloc Servile State, Bastiat Harmonies & Free Trade, Ricardo, Malthus, Mill Principles, Ruskin, Sumner Forgotten Man, Washington Up from Slavery, Milton Areopagitica, Plato Republic, Chesterton Orthodoxy & Heretics, Nietzsche, Dostoevsky Notes & Crime and Punishment, Conrad Secret Agent & Under Western Eyes, Turgenev Fathers and Sons, Hobbes, Machiavelli, full Federalist Papers, Keynes Economic Consequences, Mallock Aristocracy & Evolution, Maine Ancient Law, Lecky Map of Life, Looking Further Forward (anti-Bellamy), Bellamy Equality
- Pipeline tools: bulk_add_pd_library.py + wave2 (Gutenberg + Marxists.org)

## 3.4.1 (2026-07-08)

**Audit upgrade  -  library integrity, deps, SEO/AEO**

- Confirmed 51 bundled full texts + 11 catalog-only copyrighted entries (integrity audit clean)
- Unified knowledge base version to 3.4.1 (manifest, books, topics, changelog)
- Removed unused packages: flutter_markdown, pdfx, lottie
- Patched analyzer warnings; safe dependency bumps (supabase_flutter, equatable)
- Refreshed llms.txt / sitemap / docs LIBRARY catalog for answer engines
- App version 1.1.1+3 production web polish

## 3.1.1 (2026-07-07)

**Production Polish & Deploy**

- Cleaned stale Gutenberg raw downloads (wrong IDs removed)
- publish-web.ps1 reads kbVersion from manifest (was hardcoded 2.7.2)
- Sitemap now indexes all v2/v3 manifest claim bundles (123+ claim URLs)
- App version 1.1.0+2  -  production web deploy to destroyer.jonbailey.xyz

## 3.1.0 (2026-07-07)

**Ideological Subversion Wave 3  -  Maximum Cultural Marxism Canon**

- 12 new wave-3 claims: intersectionality, privilege/hegemony, postmodern-Marx genealogy, Columbia Frankfurt exile, Dewey progressive education, gender ideology, diversity statements, ESG capture, Marx Brumaire, commodity fetishism, journalism objectivity, Hollywood representation
- 4 new subtopics: intersectionality-identity, media-entertainment-capture, progressive-education, esg-institutional-capture
- 6 new PD/summary library texts: Marx 18th Brumaire, Burke Reflections, Acton liberty essays, Chesterton What's Wrong, Orwell Animal Farm allegory summary
- 4 new external essential-reading entries: Bloom Closing of the American Mind, Scruton Fools Frauds Firebrands, Rufo America's Cultural Revolution, Sowell Vision of the Anointed
- 24 new claim-to-book reading links across the expanded subversion tree  -  31 total subversion claims, 62 library entries

## 3.0.1 (2026-07-06)

**Mill Representative Government  -  Full Gutenberg Excerpt**

- Regenerated mill-representative-government.txt from Gutenberg #5669 (correct full text)
- Three chapters: false democracy, real vs. supposed interest, mode of voting
- Bakunin Gutenberg #36568 raw archived; full text confirmed in library

## 3.0.0 (2026-07-06)

**Ideological Subversion  -  Complete Canon (v3)**

- 4 new subtopics: Lukács, Soviet active measures, education capture, NGO/DEI networks
- 9 new wave-2 claims: Lukács reification, Adorno culture industry, Fabian permeation, Comintern fronts, DEI, school boards, NGO 990s, Trotsky proletarian culture
- 2 more PD texts: Trotsky Literature and Revolution, Marx Wage Labour and Capital
- 6 copyrighted essential-reading entries (Freire, Pluckrose, Marcuse, Adorno, Alinsky, CRT anthology) with Open Library links
- Library UI: bundled PD vs essential external sections; claim links open in-app or externally
- 20+ new claim-to-book reading links across the subversion tree

## 2.9.0 (2026-07-06)

**Source Link Audit + PD Library Wave**

- Audited all cultural-subversion source URLs; fixed 404s (Freire IEP, Horkheimer MIA index, OLL Tocqueville/Mill, LOC title, IRS EO-BMF)
- Replaced bot-blocked Britannica links with Wikipedia equivalents; added Dutschke/long-march Wikipedia source
- 8 new public-domain library texts: Spencer, Sumner (full), Engels, Fabian Essays, Mill Rep. Gov., Bakunin (full), Lenin State & Revolution, Marx German Ideology
- 9 new claim-to-book reading links tying PD canon to ideological-subversion claims

## 2.8.0 (2026-07-06)

**Ideological Subversion & Cultural Marxism Pack**

- New topic tree: Ideological Subversion & Cultural Marxism (6 subtopics)
- 10 new claims: Gramsci hegemony, Frankfurt School, Marcuse repressive tolerance, institution capture, critical pedagogy lineage
- 2 new PD library texts: Lenin What Is To Be Done, Marx Critique of the Gotha Programme
- Reading links for Tocqueville, Mill, Manifesto, Lenin tied to subversion claims
- Scope expands beyond economics to culture, institutions, and consciousness  -  still fully sourced

## 2.7.2 (2026-07-05)

**SEO, AEO & Cloudflare Pass**

- llms.txt for answer-engine crawlers; expanded robots.txt AI bot rules
- Auto-generated sitemap.xml with all claims, library books, and core routes
- FAQPage + WebSite JSON-LD; richer meta descriptions and OG tags
- Cloudflare _headers: icon caching, COOP/CORP, service worker no-cache
- Library reader route fix; share URLs point to destroyer.jonbailey.xyz
- Removed local machine paths and Supabase project ref from committed tooling

## 2.7.1 (2026-07-05)

**Publish Readiness  -  SEO, Lighthouse & Web Polish**

- robots.txt and sitemap.xml for crawlers
- Open Graph, Twitter Card, canonical URL, and JSON-LD structured data
- Security headers: HSTS, Permissions-Policy, X-Robots-Tag index
- PWA manifest scope/start_url/id hardened
- Lighthouse audit tooling  -  mobile + desktop reports in tools/reports/
- Loading splash accessibility: aria-live, noscript fallback, zoom-friendly viewport

## 2.7.0 (2026-07-05)

**Web Performance & American Canon Expansion**

- Web startup: deferred Supabase, claims index, and search bootstrap after first frame
- System font stacks on web  -  no Google Fonts CDN fetches at runtime
- Preload hints and cache headers for main.dart.js and flutter_bootstrap.js
- Six new PD classics: Magna Carta, Brutus I, Federalist 84, Mayflower Compact, Northwest Ordinance, Webster - Hayne
- Public library now 35 titles  -  founding canon, economics, and debate essentials

## 2.6.0 (2026-07-05)

**Expanded American Canon**

- Six new PD classics: Federalist 78, Articles of Confederation, Jefferson inaugural, Patrick Henry, Age of Reason, American Scholar
- Public library expanded to 29 titles
- Lighthouse audit tooling for mobile performance tracking

## 2.3.0 (2026-07-04)

**Production Intelligence Sync**

- Sync Latest Intelligence pipeline ready for CDN delta drops
- Auto-check on launch + user-visible changelog for every kbVersion release
- Library card layout hardened for offline grid/list rendering
- Bundled baseline refreshed  -  90+ claims, full PD reader, Argument Crusher

## 2.2.0 (2026-07-04)

**Major Content Expansion  -  50+ Priority Claims**

- 12 profit/exploitation claims: Bastiat, Hayek, Mises, BLS/BEA productivity
- 14 government intervention claims: CBO minimum wage, Stanford rent control, Singapore healthcare
- 13 historical socialism claims: USSR 1991 archives, Holodomor, North Korea, East Germany, Gosplan
- 10 Nordic myth claims: oil fund, school vouchers, Heritage/Fraser economic freedom
- 8 human nature claims: calculation & knowledge problems, tragedy of commons, public choice
- 6 founding principles claims: Locke, Madison Federalist, Bastiat, Declaration
- 14 wealth inequality claims retained with Census/BLS/World Bank/Chetty sourcing
- Knowledge base now 90+ unique fully-sourced claim/counter pairs

## 2.1.0 (2026-07-04)

**Wealth Inequality Expansion + Community Suggestions**

- 9 new fully sourced claims on poverty metrics, Fed SCF wealth, BLS wages, housing/zoning, entrepreneurship, and Piketty
- New subtopics: Poverty Metrics and Wealth Distribution
- Public-domain Bastiat quote on legal plunder vs. market dispersion
- Suggest New Claim flow for signed-in users (moderated review queue)
- Home dashboard: recent updates strip and knowledge-base freshness badge

## 2.0.0 (2026-07-04)

**Library Reader & Argument Crusher**

- Full in-app reader for Bastiat's The Law with TOC, search, highlights, and notes
- Argument Crusher: curated claim mapping, structured responses, debate history, PDF/PNG export
- v2 curated claim seeds: wealth inequality, historical socialism, Nordic myth
- Sync Latest Intelligence: versioned delta sync, changelog, auto-check on launch
- Offline-first overlay store  -  bundled knowledge works without network

## 1.0.0 (2026-07-04)

**Initial Knowledge Base Release**

- 45 fully-sourced claim/counter pairs across 10 topic categories
- Argument Crusher with semantic search over curated knowledge base
- Public domain library: Smith, Bastiat, Locke, Federalist Papers
- Interactive charts on key claims (poverty, mobility, GDP comparisons)
- Google, Apple, and magic-link authentication
- Offline-first architecture with optional Supabase sync
- Daily Based Insight rotation on home dashboard
