import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/data/services/update_service.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/dictionary_screen.dart';
import 'package:my_app/presentation/screens/home_dashboard_screen.dart';
import 'package:my_app/presentation/screens/lessons_hub_screen.dart';
import 'package:my_app/presentation/screens/pronunciation_studio_screen.dart';
import 'package:my_app/presentation/screens/settings_screen.dart';
import 'package:my_app/presentation/widgets/update_dialog.dart';

final currentTabIndexProvider = StateProvider<int>((ref) => 0);

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  bool _autoChecked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runSilentUpdateCheck();
      _refreshNotificationsSilently();
    });
  }

  Future<void> _refreshNotificationsSilently() async {
    if (!mounted) return;
    if (ref.read(isOnlineProvider)) {
      await ref.read(notificationsProvider.notifier).refresh();
    }
  }

  /// Silently checks GitHub Releases on startup when enabled and online.
  /// Never displays errors to the user if offline or if the API fails.
  Future<void> _runSilentUpdateCheck() async {
    if (_autoChecked || !mounted) return;
    _autoChecked = true;

    final autoEnabled = ref.read(autoCheckUpdatesProvider);
    final isOnline = ref.read(isOnlineProvider);
    if (!autoEnabled || !isOnline) return;

    final result = await ref
        .read(updateServiceProvider)
        .checkForUpdate(isOnline: isOnline);

    if (!mounted) return;
    if (result.status == UpdateStatus.updateAvailable &&
        result.releaseInfo != null) {
      await UpdateDialog.show(
        context,
        currentVersion: result.currentVersion,
        release: result.releaseInfo!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabIndex = ref.watch(currentTabIndexProvider);

    const pages = <Widget>[
      HomeDashboardScreen(),
      LessonsHubScreen(),
      PronunciationStudioScreen(),
      DictionaryScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: tabIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabIndex,
        onDestinationSelected: (idx) =>
            ref.read(currentTabIndexProvider.notifier).state = idx,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: context.l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: context.l10n.navLessons,
          ),
          NavigationDestination(
            icon: Container(
              padding: const EdgeInsetsDirectional.all(8),
              decoration: BoxDecoration(
                color: tabIndex == 2
                    ? AppTheme.primaryIndigo
                    : AppTheme.primaryIndigo.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.mic,
                color: tabIndex == 2 ? Colors.white : AppTheme.primaryIndigo,
              ),
            ),
            label: context.l10n.navSpeak,
          ),
          NavigationDestination(
            icon: const Icon(Icons.translate_outlined),
            selectedIcon: const Icon(Icons.translate),
            label: context.l10n.navDictionary,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: context.l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
