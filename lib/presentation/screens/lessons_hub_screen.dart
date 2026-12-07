import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/lesson_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/lesson_alphabet_screen.dart';
import 'package:my_app/presentation/screens/lesson_digraphs_screen.dart';
import 'package:my_app/presentation/screens/lesson_fruits_screen.dart';
import 'package:my_app/presentation/screens/lesson_negation_screen.dart';
import 'package:my_app/presentation/screens/lesson_silent_letters_screen.dart';
import 'package:my_app/presentation/screens/lesson_templates_screen.dart';
import 'package:my_app/presentation/screens/phonics_letter_sounds_screen.dart';
import 'package:my_app/presentation/screens/phonics_levels_screen.dart';
import 'package:my_app/presentation/screens/video_lessons_screen.dart';

void openLessonScreen(BuildContext context, LessonModel lesson) {
  Widget screen;
  switch (lesson.lessonType) {
    case LessonType.alphabet:
      screen = LessonAlphabetScreen(lesson: lesson);
    case LessonType.templates:
      screen = LessonTemplatesScreen(lesson: lesson);
    case LessonType.standard:
      screen = LessonFruitsScreen(lesson: lesson);
    case LessonType.silentLetters:
      screen = LessonSilentLettersScreen(lesson: lesson);
    case LessonType.digraphs:
      screen = LessonDigraphsScreen(lesson: lesson);
    case LessonType.negation:
      screen = LessonNegationScreen(lesson: lesson);
  }
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
}

class LessonsHubScreen extends ConsumerStatefulWidget {
  const LessonsHubScreen({super.key});

  @override
  ConsumerState<LessonsHubScreen> createState() => _LessonsHubScreenState();
}

class _LessonsHubScreenState extends ConsumerState<LessonsHubScreen> {
  String _category = 'all';

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).languageCode;
    final repo = ref.read(lessonRepositoryProvider);
    final allLessons = repo.getLessons();
    final videosCount = repo.getVideos().length;
    final progress = ref.watch(progressProvider);
    final total = allLessons.length;

    final lessons = _category == 'all'
        ? allLessons
        : allLessons.where((l) => l.category == _category).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.lessonsTitle),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          // Featured Video Clips Card ("التعلم من مقاطع الفيديو")
          Card(
            color: Colors.red.shade50,
            child: ListTile(
              contentPadding: const EdgeInsetsDirectional.all(14),
              leading: CircleAvatar(
                backgroundColor: Colors.red.shade100,
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.red,
                  size: 28,
                ),
              ),
              title: Text(
                context.l10n.catVideoClips,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              subtitle: Text(
                '${context.l10n.videoPlaylistSubtitle} · ${context.l10n.videosCountLabel(formatNumber(videosCount, locale))}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const VideoLessonsScreen(),
                  ),
                );
              },
            ),
          ),

          Card(
            color: AppTheme.primaryIndigo.withValues(alpha: 0.06),
            child: ListTile(
              contentPadding: const EdgeInsetsDirectional.all(14),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: AppTheme.primaryIndigo.withValues(alpha: 0.14),
                child: const Icon(
                  Icons.record_voice_over,
                  color: AppTheme.primaryIndigo,
                  size: 28,
                ),
              ),
              title: Text(
                context.l10n.phonicsHubTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              subtitle: Text(
                '${context.l10n.phonicsHubSubtitle} · ${context.l10n.phonicsLevelsCount}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PhonicsLevelsScreen(),
                  ),
                );
              },
            ),
          ),

          Card(
            color: AppTheme.accentTeal.withValues(alpha: 0.08),
            child: ListTile(
              contentPadding: const EdgeInsetsDirectional.all(14),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: AppTheme.accentTeal.withValues(alpha: 0.16),
                child: const Icon(
                  Icons.graphic_eq,
                  color: AppTheme.accentTeal,
                  size: 28,
                ),
              ),
              title: Text(
                context.l10n.letterSoundsSectionTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              subtitle: Text(context.l10n.letterSoundsSectionSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PhonicsLetterSoundsScreen(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(context.l10n.filterAll),
                  selected: _category == 'all',
                  onSelected: (_) => setState(() => _category = 'all'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(context.l10n.catAlphabetCompound),
                  selected: _category == 'alphabet',
                  onSelected: (_) => setState(() => _category = 'alphabet'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(context.l10n.catGrammar),
                  selected: _category == 'grammar',
                  onSelected: (_) => setState(() => _category = 'grammar'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(context.l10n.catWords),
                  selected: _category == 'words',
                  onSelected: (_) => setState(() => _category = 'words'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          for (final lesson in lessons)
            () {
              final trans = lesson.translationFor(locale);
              final isDone = progress.completedLessonIds.contains(lesson.id);

              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => openLessonScreen(context, lesson),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryIndigo
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                context.l10n.lessonProgress(
                                  lesson.position,
                                  total,
                                ),
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: AppTheme.primaryIndigo,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              isDone
                                  ? Icons.check_circle
                                  : Icons.play_circle_fill,
                              color: isDone
                                  ? AppTheme.successGreen
                                  : AppTheme.primaryIndigo,
                              size: 28,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          trans.title,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          trans.explanation,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey.shade700,
                                  ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              context.l10n.durationMinutes(
                                formatNumber(lesson.durationMinutes, locale),
                              ),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(width: 14),
                            const Icon(
                              Icons.bolt,
                              size: 16,
                              color: AppTheme.warningAmber,
                            ),
                            Text(
                              context.l10n.xpRewardBadge(
                                formatNumber(lesson.xpReward, locale),
                              ),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppTheme.warningAmber,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }(),
        ],
      ),
    );
  }
}
