import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/app_release_info.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:url_launcher/url_launcher.dart';

typedef UrlLaunchCallback = Future<bool> Function(Uri uri);

/// Modern update dialog matching Section 3 specifications:
/// - Gradient header with rocket/download badge, title, and subtitle
/// - Side-by-side current vs new version comparison cards with directional arrow
/// - Light changelog box ("What's new")
/// - Action buttons: Update Now (primary), Release Page (outlined), Later (text)
class UpdateDialog extends StatelessWidget {
  const UpdateDialog({
    super.key,
    required this.currentVersion,
    required this.release,
    this.onLaunchUrl,
  });

  final String currentVersion;
  final AppReleaseInfo release;
  final UrlLaunchCallback? onLaunchUrl;

  static Future<void> show(
    BuildContext context, {
    required String currentVersion,
    required AppReleaseInfo release,
    UrlLaunchCallback? onLaunchUrl,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => UpdateDialog(
        currentVersion: currentVersion,
        release: release,
        onLaunchUrl: onLaunchUrl,
      ),
    );
  }

  Future<void> _openUrl(BuildContext context, String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    try {
      final launched = onLaunchUrl != null
          ? await onLaunchUrl!(uri)
          : await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.unableToOpenLink)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.unableToOpenLink)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final changelogText = release.changelog.trim().isNotEmpty
        ? release.changelog.trim()
        : context.l10n.noChangelogProvided;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Gradient Header
              Container(
                padding: const EdgeInsetsDirectional.all(20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryIndigo,
                      AppTheme.primaryDark,
                      AppTheme.accentTeal,
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsetsDirectional.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('🚀', style: TextStyle(fontSize: 24)),
                          SizedBox(width: 4),
                          Icon(
                            Icons.system_update_alt,
                            color: Colors.white,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.l10n.updateDialogTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${release.name} · ${ltr('v${release.version}')}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsetsDirectional.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 2. Version Comparison Bar
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Text(
                              context.l10n.updateCurrentCardLabel(
                                ltr(currentVersion),
                              ),
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(color: Colors.grey.shade800),
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsetsDirectional.symmetric(horizontal: 6),
                          child: Icon(
                            Icons.arrow_forward,
                            color: AppTheme.primaryIndigo,
                            size: 20,
                          ),
                        ),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.green.shade300),
                            ),
                            child: Text(
                              context.l10n.updateNewCardLabel(
                                ltr(release.version),
                              ),
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: AppTheme.successGreen,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 3. What's New Container
                    Text(
                      context.l10n.whatsNewTitle,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsetsDirectional.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.cardBorder),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 150),
                        child: SingleChildScrollView(
                          child: Text(
                            changelogText,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(height: 1.5),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 4. Action Buttons
                    FilledButton.icon(
                      onPressed: () => _openUrl(
                        context,
                        release.downloadUrl.isNotEmpty
                            ? release.downloadUrl
                            : release.htmlUrl,
                      ),
                      icon: const Icon(Icons.download),
                      label: Text(context.l10n.updateNowBtn),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: release.htmlUrl.isNotEmpty
                                ? () => _openUrl(context, release.htmlUrl)
                                : null,
                            icon: const Icon(Icons.open_in_new, size: 18),
                            label: Text(context.l10n.releasePageBtn),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(context.l10n.laterBtn),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
