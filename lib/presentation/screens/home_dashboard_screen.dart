import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/local/offline_seed_data.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/lessons_hub_screen.dart';
import 'package:my_app/presentation/screens/main_shell_screen.dart';
import 'package:my_app/presentation/screens/notifications_screen.dart';
import 'package:my_app/presentation/screens/phonics_blending_screen.dart';
import 'package:my_app/presentation/screens/phonics_letter_sounds_screen.dart';
import 'package:my_app/presentation/screens/phonics_levels_screen.dart';
import 'package:my_app/presentation/screens/quiz_screen.dart';
import 'package:my_app/presentation/screens/video_lessons_screen.dart';
import 'package:my_app/presentation/screens/word_building_screen.dart';
import 'package:my_app/presentation/widgets/offline_banner.dart';
import 'package:my_app/presentation/widgets/siraj_logo.dart';

class HomeDashboardScreen extends ConsumerStatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  ConsumerState<HomeDashboardScreen> createState() =>
      _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen> {
  bool _preloading = false;

  Future<void> _preloadAllAudio() async {
    setState(() => _preloading = true);
    final service = ref.read(hiveAudioServiceProvider);
    final isOnline = ref.read(isOnlineProvider);
    await service.preloadAllOfflineAudio(isOnline: isOnline);
    ref.read(audioCacheStatsProvider.notifier).state = service.getStats();
    if (!mounted) return;
    setState(() => _preloading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.audioPreloadComplete)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).languageCode;
    final progress = ref.watch(progressProvider);
    final audioStats = ref.watch(audioCacheStatsProvider);
    final repo = ref.read(lessonRepositoryProvider);
    final lessons = repo.getLessons();
    final videosCount = repo.getVideos().length;
    final isOnline = ref.watch(isOnlineProvider);
    final notifState = ref.watch(notificationsProvider);

    final todayStr = formatDate(DateTime.now(), locale);
    final pctStr = formatNumber(progress.dailyProgressPercent, locale);
    final xpStr = formatNumber(progress.xpTotal, locale);

    void openLessonById(String id) {
      final match = lessons.where((l) => l.id == id);
      if (match.isNotEmpty) {
        openLessonScreen(context, match.first);
      } else {
        ref.read(currentTabIndexProvider.notifier).state = 1;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SirajLogo(size: 30),
            const SizedBox(width: 10),
            Text(context.l10n.brandTitle),
          ],
        ),
        actions: [
          const Padding(
            padding: EdgeInsetsDirectional.only(end: 6),
            child: Center(child: OfflineStatusChip()),
          ),
          IconButton(
            icon: Badge.count(
              count: notifState.unreadCount,
              isLabelVisible: notifState.unreadCount > 0,
              child: const Icon(Icons.notifications_outlined),
            ),
            tooltip: context.l10n.notificationsTitle,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: context.l10n.settingsTitle,
            onPressed: () =>
                ref.read(currentTabIndexProvider.notifier).state = 4,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          // Header Greeting + XP & Progress Card
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.welcomeToUniMate,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${context.l10n.learnerTitle} · $todayStr',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.grey.shade700),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.amber.shade200),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.bolt,
                              size: 18,
                              color: AppTheme.warningAmber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              context.l10n.totalXpLabel(xpStr),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.warningAmber,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.dailyGoalTitle,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        context.l10n.dailyProgressLabel(pctStr),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppTheme.primaryIndigo,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress.dailyProgressPercent / 100.0,
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _StatPill(
                        label: context.l10n.completedLessonsCount,
                        value: formatNumber(
                            progress.completedLessonIds.length, locale),
                        icon: Icons.school,
                      ),
                      const SizedBox(width: 8),
                      _StatPill(
                        label: context.l10n.wordsLearnedCount,
                        value: formatNumber(progress.wordsPracticed, locale),
                        icon: Icons.translate,
                      ),
                      const SizedBox(width: 8),
                      _StatPill(
                        label: context.l10n.quizzesPassedCount,
                        value: formatNumber(progress.quizzesPassed, locale),
                        icon: Icons.check_circle,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 2-Column Categories Grid (inspired by uploaded UI screenshots + Video Clips)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 10, bottom: 8),
            child: Text(
              context.l10n.categoriesTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [
              _CategoryCard(
                title: context.l10n.catVideoClips,
                subtitle: context.l10n.videosCountLabel(
                  formatNumber(videosCount, locale),
                ),
                icon: Icons.play_circle_fill,
                iconColor: Colors.red.shade600,
                iconBg: Colors.red.shade50,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const VideoLessonsScreen(),
                    ),
                  );
                },
              ),
              _CategoryCard(
                title: context.l10n.catPhonicsSystem,
                subtitle: context.l10n.phonicsLevelsCount,
                icon: Icons.record_voice_over,
                iconColor: AppTheme.primaryIndigo,
                iconBg: Colors.indigo.shade50,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PhonicsLevelsScreen(),
                    ),
                  );
                },
              ),
              _CategoryCard(
                title: context.l10n.letterSoundsSectionTitle,
                subtitle: context.l10n.letterSoundsSectionSubtitle,
                icon: Icons.graphic_eq,
                iconColor: AppTheme.accentTeal,
                iconBg: Colors.teal.shade50,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PhonicsLetterSoundsScreen(),
                    ),
                  );
                },
              ),
              _CategoryCard(
                title: context.l10n.blendingTitle,
                subtitle: context.l10n.phonicsLevelsCount,
                icon: Icons.grid_view_rounded,
                iconColor: AppTheme.accentTeal,
                iconBg: Colors.teal.shade50,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PhonicsBlendingScreen(),
                    ),
                  );
                },
              ),
              _CategoryCard(
                title: context.l10n.wordBuildingTitle,
                subtitle: context.l10n.wordBuildingSubtitle,
                icon: Icons.extension,
                iconColor: AppTheme.warningAmber,
                iconBg: Colors.orange.shade50,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const WordBuildingScreen(),
                    ),
                  );
                },
              ),
              _CategoryCard(
                title: context.l10n.catAlphabetCompound,
                subtitle: context.l10n.lessonsCountLabel(
                  formatNumber(3, locale),
                ),
                icon: Icons.abc,
                iconColor: Colors.teal.shade700,
                iconBg: Colors.teal.shade50,
                onTap: () => openLessonById(OfflineSeedData.lessonDigraphsId),
              ),
              _CategoryCard(
                title: context.l10n.catGrammar,
                subtitle: context.l10n.lessonsCountLabel(
                  formatNumber(2, locale),
                ),
                icon: Icons.rule,
                iconColor: AppTheme.primaryIndigo,
                iconBg: Colors.indigo.shade50,
                onTap: () => openLessonById(OfflineSeedData.lessonNegationId),
              ),
              _CategoryCard(
                title: context.l10n.catWords,
                subtitle: context.l10n.lessonsCountLabel(
                  formatNumber(2, locale),
                ),
                icon: Icons.menu_book,
                iconColor: Colors.blue.shade700,
                iconBg: Colors.blue.shade50,
                onTap: () => openLessonById(OfflineSeedData.lessonFruitsId),
              ),
              _CategoryCard(
                title: context.l10n.catMyDictionary,
                subtitle: context.l10n.videosCountLabel(
                  formatNumber(repo.getVocabulary().length, locale),
                ),
                icon: Icons.library_books,
                iconColor: Colors.amber.shade800,
                iconBg: Colors.amber.shade50,
                onTap: () =>
                    ref.read(currentTabIndexProvider.notifier).state = 3,
              ),
              _CategoryCard(
                title: context.l10n.catPrepositions,
                subtitle: context.l10n.lessonsCountLabel(
                  formatNumber(1, locale),
                ),
                icon: Icons.compare_arrows,
                iconColor: Colors.pink.shade600,
                iconBg: Colors.pink.shade50,
                onTap: () => openLessonById(OfflineSeedData.lessonTemplatesId),
              ),
              _CategoryCard(
                title: context.l10n.catPhrases,
                subtitle: context.l10n.lessonsCountLabel(
                  formatNumber(1, locale),
                ),
                icon: Icons.chat_bubble,
                iconColor: Colors.deepPurple.shade600,
                iconBg: Colors.deepPurple.shade50,
                onTap: () => openLessonById(OfflineSeedData.lessonTemplatesId),
              ),
              _CategoryCard(
                title: context.l10n.catQuizzes,
                subtitle: context.l10n.lessonsCountLabel(
                  formatNumber(lessons.length, locale),
                ),
                icon: Icons.quiz,
                iconColor: Colors.green.shade700,
                iconBg: Colors.green.shade50,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => QuizScreen(
                        lessonId: OfflineSeedData.lessonFruitsId,
                        lessonTitle: context.l10n.catQuizzes,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Offline Hive Audio Cache Card
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.storage, color: AppTheme.accentTeal),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.l10n.offlineReadyTitle,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                      Text(
                        isOnline
                            ? context.l10n.onlineMode
                            : context.l10n.offlineMode,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.audioFilesCachedCount(
                      formatNumber(audioStats.fileCount, locale),
                    ),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.hiveStorageSize(audioStats.totalKbFormatted),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _preloading ? null : _preloadAllAudio,
                    icon: _preloading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.download_for_offline),
                    label: Text(
                      _preloading
                          ? context.l10n.downloadingAudio
                          : context.l10n.downloadAllAudio,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Featured Lesson Path Cards (with Duration + XP)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 8, bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.quickAccessLessons,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton(
                  onPressed: () =>
                      ref.read(currentTabIndexProvider.notifier).state = 1,
                  child: Text(context.l10n.navLessons),
                ),
              ],
            ),
          ),
          for (final lesson in lessons)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryIndigo.withValues(alpha: 0.1),
                  child: const Icon(
                    Icons.play_arrow,
                    color: AppTheme.primaryIndigo,
                  ),
                ),
                title: Text(lesson.translationFor(locale).title),
                subtitle: Text(
                  '${context.l10n.durationMinutes(formatNumber(lesson.durationMinutes, locale))} · ${context.l10n.xpRewardBadge(formatNumber(lesson.xpReward, locale))}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openLessonScreen(context, lesson),
              ),
            ),

          // Live GitHub Notifications Preview
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.notificationsTitle,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const NotificationsScreen(),
                            ),
                          );
                        },
                        child: Text(context.l10n.refreshNotificationsBtn),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (notifState.items.isEmpty)
                    Text(context.l10n.noNotificationsYet)
                  else
                    for (final n in notifState.items.take(2))
                      ListTile(
                        contentPadding: EdgeInsetsDirectional.zero,
                        leading: Icon(
                          Icons.notifications_active,
                          color: notifState.readIds.contains(n.id)
                              ? Colors.grey
                              : AppTheme.primaryIndigo,
                        ),
                        title: Text(n.titleFor(locale)),
                        subtitle: Text(
                          n.bodyFor(locale),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const NotificationsScreen(),
                            ),
                          );
                        },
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

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsetsDirectional.all(8),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: AppTheme.surfaceBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: AppTheme.primaryIndigo),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
