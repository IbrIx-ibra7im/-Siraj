import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/services/update_service.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/auth_screen.dart';
import 'package:my_app/presentation/widgets/update_dialog.dart';

/// Matches Settings mockups on Page 4 (Language RTL/LTR) and Page 13 (Audio & Language),
/// plus Hive offline database & audio cache management and Account sync.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _cachingAudio = false;
  bool _checkingUpdates = false;

  Future<void> _checkForUpdatesManually() async {
    if (_checkingUpdates) return;
    setState(() => _checkingUpdates = true);
    final isOnline = ref.read(isOnlineProvider);
    final result = await ref
        .read(updateServiceProvider)
        .checkForUpdate(isOnline: isOnline);
    if (!mounted) return;
    setState(() => _checkingUpdates = false);

    switch (result.status) {
      case UpdateStatus.updateAvailable:
        if (result.releaseInfo != null) {
          await UpdateDialog.show(
            context,
            currentVersion: result.currentVersion,
            release: result.releaseInfo!,
          );
        }
      case UpdateStatus.upToDate:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.appIsUpToDate(ltr(result.currentVersion)),
            ),
          ),
        );
      case UpdateStatus.error:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.updateCheckFailed)),
        );
    }
  }

  Future<void> _preloadAudio() async {
    setState(() => _cachingAudio = true);
    final svc = ref.read(hiveAudioServiceProvider);
    final isOnline = ref.read(isOnlineProvider);
    await svc.preloadAllOfflineAudio(isOnline: isOnline);
    ref.read(audioCacheStatsProvider.notifier).state = svc.getStats();
    if (!mounted) return;
    setState(() => _cachingAudio = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.audioPreloadComplete)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = ref.watch(localeProvider);
    final isArabic = currentLocale.languageCode == 'ar';
    final settings = ref.watch(learningSettingsProvider);
    final settingsCtrl = ref.read(learningSettingsProvider.notifier);
    final profile = ref.watch(userProfileProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final simulatedOffline =
        ref.read(isOnlineProvider.notifier).simulatedOffline;
    final audioStats = ref.watch(audioCacheStatsProvider);
    final lessonRepo = ref.read(lessonRepositoryProvider);
    final localeCode = currentLocale.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          // Section 1: Settings -> Language (Page 4 mockup)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: Text(
              context.l10n.settingsLanguagePath,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryIndigo,
                  ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.appLanguage,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  _LanguageRadioTile(
                    title: context.l10n.arabicLabel,
                    subtitle: isArabic
                        ? '${context.l10n.rtlLabel} · ${context.l10n.currentLanguage}'
                        : context.l10n.rtlLabel,
                    selected: isArabic,
                    onTap: () =>
                        ref.read(localeProvider.notifier).setLocale('ar'),
                  ),
                  const SizedBox(height: 8),
                  _LanguageRadioTile(
                    title: context.l10n.englishLabel,
                    subtitle: !isArabic
                        ? '${context.l10n.ltrLabel} · ${context.l10n.currentLanguage}'
                        : context.l10n.ltrLabel,
                    selected: !isArabic,
                    onTap: () =>
                        ref.read(localeProvider.notifier).setLocale('en'),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsetsDirectional.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.instantSwitchTitle,
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.l10n.instantSwitchDesc,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.save, size: 16),
                        label: Text(context.l10n.savedLocally),
                      ),
                      Chip(
                        avatar: Icon(
                          profile.syncedWithCloud
                              ? Icons.cloud_done
                              : Icons.sync,
                          size: 16,
                        ),
                        label: Text(
                          profile.syncedWithCloud
                              ? context.l10n.syncedToAccount
                              : context.l10n.pendingSync,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Section 2: Settings -> Audio & Language (Page 13 mockup)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: Text(
              context.l10n.settingsAudioPath,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryIndigo,
                  ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.explanationLanguage,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(context.l10n.arabicLangOption),
                        selected: settings.explanationLang == 'ar',
                        onSelected: (_) => settingsCtrl.setExplanationLang('ar'),
                      ),
                      ChoiceChip(
                        label: Text(context.l10n.englishLangOption),
                        selected: settings.explanationLang == 'en',
                        onSelected: (_) => settingsCtrl.setExplanationLang('en'),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Text(
                    context.l10n.audioLanguage,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(context.l10n.arabicLangOption),
                        selected: settings.audioLang == 'ar',
                        onSelected: (_) => settingsCtrl.setAudioLang('ar'),
                      ),
                      ChoiceChip(
                        label: Text(context.l10n.englishLangOption),
                        selected: settings.audioLang == 'en',
                        onSelected: (_) => settingsCtrl.setAudioLang('en'),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Text(
                    context.l10n.englishAccent,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(context.l10n.usAccentBtn),
                        selected: settings.accent == 'us',
                        onSelected: (_) => settingsCtrl.setAccent('us'),
                      ),
                      ChoiceChip(
                        label: Text(context.l10n.ukAccentBtn),
                        selected: settings.accent == 'uk',
                        onSelected: (_) => settingsCtrl.setAccent('uk'),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  SwitchListTile(
                    contentPadding: EdgeInsetsDirectional.zero,
                    title: Text(context.l10n.readArabicExplanationTitle),
                    subtitle: Text(context.l10n.readArabicExplanationDesc),
                    value: settings.readArabicAloud,
                    onChanged: (v) => settingsCtrl.setReadArabicAloud(v),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Section 3: Hive Offline Database & Audio Cache
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: Text(
              context.l10n.hiveOfflineStorageTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryIndigo,
                  ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.hiveCachedLessons(
                      formatNumber(lessonRepo.getLessons().length, localeCode),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.hiveCachedVocab(
                      formatNumber(
                        lessonRepo.getVocabulary().length,
                        localeCode,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.hiveCachedAudio(
                      formatNumber(audioStats.fileCount, localeCode),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.hiveStorageSize(audioStats.totalKbFormatted),
                  ),
                  const Divider(height: 24),
                  SwitchListTile(
                    contentPadding: EdgeInsetsDirectional.zero,
                    title: Text(context.l10n.simulateOfflineMode),
                    subtitle: Text(context.l10n.simulateOfflineDesc),
                    value: simulatedOffline,
                    onChanged: (v) => ref
                        .read(isOnlineProvider.notifier)
                        .setSimulatedOffline(v),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _cachingAudio ? null : _preloadAudio,
                        icon: const Icon(Icons.download_for_offline),
                        label: Text(context.l10n.downloadAllAudio),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final svc = ref.read(hiveAudioServiceProvider);
                          await svc.clearCache();
                          ref.read(audioCacheStatsProvider.notifier).state =
                              svc.getStats();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.l10n.audioCacheCleared),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.delete_outline),
                        label: Text(context.l10n.clearAudioCache),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Section 4: Account & Sync
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: Text(
              context.l10n.accountSectionTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryIndigo,
                  ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.signedInAs(
                      profile.isGuest
                          ? context.l10n.guestUser
                          : profile.displayName,
                    ),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (profile.email != null) ...[
                    const SizedBox(height: 4),
                    Text(profile.email!, textDirection: TextDirection.ltr),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (!profile.isGuest && isOnline)
                        FilledButton.tonalIcon(
                          onPressed: () async {
                            final ok = await ref
                                .read(userProfileProvider.notifier)
                                .syncPending();
                            if (context.mounted && ok) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(context.l10n.syncCompleted),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.sync),
                          label: Text(context.l10n.syncNow),
                        ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          if (profile.isGuest) {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const AuthScreen(),
                              ),
                            );
                          } else {
                            await ref
                                .read(userProfileProvider.notifier)
                                .signOut();
                          }
                        },
                        icon: Icon(
                          profile.isGuest ? Icons.login : Icons.logout,
                        ),
                        label: Text(
                          profile.isGuest
                              ? context.l10n.signInBtn
                              : context.l10n.signOutBtn,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Section 5: App Updates via GitHub Releases
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: Text(
              context.l10n.settingsUpdatesTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryIndigo,
                  ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.currentVersionLabel(
                      ltr(
                        ref.watch(currentAppVersionProvider).valueOrNull ??
                            '1.0.0',
                      ),
                    ),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsetsDirectional.zero,
                    title: Text(context.l10n.autoCheckUpdatesTitle),
                    subtitle: Text(context.l10n.autoCheckUpdatesDesc),
                    value: ref.watch(autoCheckUpdatesProvider),
                    onChanged: (val) => ref
                        .read(autoCheckUpdatesProvider.notifier)
                        .setEnabled(val),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed:
                        _checkingUpdates ? null : _checkForUpdatesManually,
                    icon: _checkingUpdates
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.system_update),
                    label: Text(
                      _checkingUpdates
                          ? context.l10n.checkingForUpdates
                          : context.l10n.checkForUpdatesNow,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageRadioTile extends StatelessWidget {
  const _LanguageRadioTile({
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
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsetsDirectional.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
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
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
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
