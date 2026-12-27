import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../themes/themes.dart';
import '../../../utils/app_constants.dart';
import 'app_logo.dart';

/// About / legal sheet: privacy policy, support, source, and open-source
/// licenses. Reachable from the Home app bar on every platform so the
/// privacy policy is one tap away inside the app (App Store Review 5.1.1).
Future<void> showAboutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.navyDark,
    builder: (context) => const AboutSheet(),
  );
}

class AboutSheet extends StatelessWidget {
  const AboutSheet({super.key});

  static Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AppLogo(size: 56)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppConstants.appName,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            AppConstants.appSubtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Knowledge base ${AppConstants.knowledgeBaseVersion} · '
            'updated ${AppConstants.knowledgeBaseUpdated}',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Free, open source, and fully usable offline. No account, no ads, '
            'no tracking. Your notes, favorites, and debate history stay on '
            'this device.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          _AboutLink(
            icon: Icons.privacy_tip_outlined,
            label: 'Privacy Policy',
            onTap: () => _open(AppConstants.privacyPolicyUrl),
          ),
          _AboutLink(
            icon: Icons.help_outline_rounded,
            label: 'Support',
            onTap: () => _open(AppConstants.supportUrl),
          ),
          _AboutLink(
            icon: Icons.bug_report_outlined,
            label: 'Report a bug on GitHub',
            onTap: () => _open(AppConstants.githubIssuesUrl),
          ),
          _AboutLink(
            icon: Icons.language_rounded,
            label: 'Website',
            onTap: () => _open(AppConstants.websiteUrl),
          ),
          _AboutLink(
            icon: Icons.code_rounded,
            label: 'Source code (MIT)',
            onTap: () => _open(AppConstants.sourceCodeUrl),
          ),
          _AboutLink(
            icon: Icons.description_outlined,
            label: 'Open-source licenses',
            onTap: () => showLicensePage(
              context: context,
              applicationName: AppConstants.appName,
              applicationLegalese: 'MIT License · Pitchfork-and-Torch',
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutLink extends StatelessWidget {
  const _AboutLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      leading: Icon(icon, color: AppColors.gold, size: 20),
      title: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textMuted,
        size: 20,
      ),
      onTap: onTap,
    );
  }
}
