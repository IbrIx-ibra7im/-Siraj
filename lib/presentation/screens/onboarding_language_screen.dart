import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/widgets/siraj_logo.dart';

/// Matches the first-launch mockup (Pages 1 & 3):
/// automatically detects device language (`PlatformDispatcher.instance.locale`)
/// and lets the user confirm Arabic (RTL) or English (LTR) before continuing.
class OnboardingLanguageScreen extends ConsumerWidget {
  const OnboardingLanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);
    final isArabic = currentLocale.languageCode == 'ar';
    final detectedCode = LocaleController.detectedDeviceLanguageCode();
    final detectedLabel = detectedCode == 'ar'
        ? context.l10n.arabicLabel
        : context.l10n.englishLabel;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.welcomeToUniMate),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  const Center(child: SirajLogo(size: 80)),
                  const SizedBox(height: 14),
                  Text(
                    context.l10n.brandTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppTheme.primaryIndigo,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.welcomeBilingual,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey.shade700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.deviceLanguageDetected(detectedLabel),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                  const SizedBox(height: 24),
                  _LanguageOptionCard(
                    title: context.l10n.arabicLabel,
                    subtitle: context.l10n.arabicSubtitle,
                    selected: isArabic,
                    onTap: () =>
                        ref.read(localeProvider.notifier).setLocale('ar'),
                  ),
                  const SizedBox(height: 12),
                  _LanguageOptionCard(
                    title: context.l10n.englishLabel,
                    subtitle: context.l10n.englishSubtitle,
                    selected: !isArabic,
                    onTap: () =>
                        ref.read(localeProvider.notifier).setLocale('en'),
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: () async {
                      ref.read(onboardingCompleteProvider.notifier).state =
                          true;
                      await ref
                          .read(settingsBoxProvider)
                          .put('first_launch_done', true);
                    },
                    child: Text(context.l10n.continueBtn),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.changeLanguageLaterHint,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsetsDirectional.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppTheme.primaryIndigo : AppTheme.cardBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade700,
                        ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppTheme.primaryIndigo : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
