import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/lesson_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/lesson_alphabet_screen.dart';
import 'package:my_app/presentation/screens/lesson_fruits_screen.dart';
import 'package:my_app/presentation/screens/lesson_silent_letters_screen.dart';
import 'package:my_app/presentation/screens/lesson_templates_screen.dart';
import 'package:my_app/presentation/screens/main_shell_screen.dart';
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

  void _openLesson(LessonModel lesson) {
    Widget target;
    switch (lesson.lessonType) {
      case LessonType.alphabet:
        target = LessonAlphabetScreen(lesson: lesson);
      case LessonType.templates:
        target = LessonTemplatesScreen(lesson: lesson);
      case LessonType.standard:
        target = LessonFruitsScreen(lesson: lesson);
      case LessonType.silentLetters:
        target = LessonSilentLettersScreen(lesson: lesson);
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => target));
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).languageCode;
    final profile = ref.watch(userProfileProvider);
    final progress = ref.watch(progressProvider);
    final audioStats = ref.watch(audioCacheStatsProvider);
    final lessons = ref.read(lessonRepositoryProvider).getLessons();
    final isOnline = ref.watch(isOnlineProvider);

    final displayName =
        profile.isGuest ? context.l10n.guestUser : profile.displayName;
    final todayStr = formatDate(DateTime.now(), locale);
    final pctStr = formatNumber(progress.dailyProgressPercent, locale);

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
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 12),
            child: Center(child: OfflineStatusChip()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          // Greeting & Date Card
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.dashboardGreeting(displayName),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${context.l10n.dashboardSubtitle} · $todayStr',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade700,
                        ),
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
                  const SizedBox(height: 16),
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

          // Weekly Activity Chart (Section 9: المخططات)
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.weeklyStatsTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 110,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _DayBar(label: context.l10n.daySat, ratio: 0.45),
                        _DayBar(label: context.l10n.daySun, ratio: 0.70),
                        _DayBar(label: context.l10n.dayMon, ratio: 0.55),
                        _DayBar(label: context.l10n.dayTue, ratio: 0.85),
                        _DayBar(label: context.l10n.dayWed, ratio: 0.65),
                        _DayBar(
                          label: context.l10n.dayThu,
                          ratio: (progress.dailyProgressPercent / 100)
                              .clamp(0.15, 1.0),
                          highlight: true,
                        ),
                        _DayBar(label: context.l10n.dayFri, ratio: 0.30),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Study Schedule (Section 9: الجداول الدراسية)
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.studyScheduleTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  _ScheduleTile(
                    day: context.l10n.daySat,
                    title: context.l10n.scheduleAlphabet,
                    done: progress.completedLessonIds
                        .contains('lesson-1-alphabet'),
                  ),
                  _ScheduleTile(
                    day: context.l10n.dayMon,
                    title: context.l10n.scheduleTemplates,
                    done: progress.completedLessonIds
                        .contains('lesson-2-templates'),
                  ),
                  _ScheduleTile(
                    day: context.l10n.dayWed,
                    title: context.l10n.scheduleFruits,
                    done:
                        progress.completedLessonIds.contains('lesson-3-fruits'),
                  ),
                  _ScheduleTile(
                    day: context.l10n.dayThu,
                    title: context.l10n.scheduleSilentLetters,
                    done:
                        progress.completedLessonIds.contains('lesson-4-silent'),
                  ),
                ],
              ),
            ),
          ),

          // Quick Access Lessons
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
                  child: Text(
                    formatNumber(lesson.position, locale),
                    style: const TextStyle(
                      color: AppTheme.primaryIndigo,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(lesson.translationFor(locale).title),
                subtitle: Text(
                  lesson.translationFor(locale).explanation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _openLesson(lesson),
              ),
            ),

          // Bilingual Notifications Preview (Section 9)
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.notificationsTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsetsDirectional.zero,
                    leading: const Icon(Icons.notifications_active,
                        color: AppTheme.primaryIndigo),
                    title: Text(context.l10n.sampleNotificationReminderTitle),
                    subtitle: Text(context.l10n.sampleNotificationReminderBody),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsetsDirectional.zero,
                    leading: const Icon(Icons.offline_pin,
                        color: AppTheme.accentTeal),
                    title: Text(context.l10n.sampleNotificationStreakTitle),
                    subtitle: Text(context.l10n.sampleNotificationStreakBody),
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

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.label,
    required this.ratio,
    this.highlight = false,
  });

  final String label;
  final double ratio;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 22,
          height: 75 * ratio,
          decoration: BoxDecoration(
            color: highlight
                ? AppTheme.primaryIndigo
                : AppTheme.primaryIndigo.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  const _ScheduleTile({
    required this.day,
    required this.title,
    required this.done,
  });

  final String day;
  final String title;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsetsDirectional.zero,
      dense: true,
      leading: Chip(label: Text(day)),
      title: Text(title),
      trailing: Icon(
        done ? Icons.check_circle : Icons.radio_button_unchecked,
        color: done ? AppTheme.successGreen : Colors.grey,
      ),
    );
  }
}
