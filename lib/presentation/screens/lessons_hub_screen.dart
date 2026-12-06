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

class LessonsHubScreen extends ConsumerWidget {
  const LessonsHubScreen({super.key});

  void _openLesson(BuildContext context, LessonModel lesson) {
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
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider).languageCode;
    final lessons = ref.read(lessonRepositoryProvider).getLessons();
    final progress = ref.watch(progressProvider);
    final total = lessons.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.lessonsTitle),
      ),
      body: ListView.builder(
        padding: const EdgeInsetsDirectional.all(16),
        itemCount: lessons.length,
        itemBuilder: (context, index) {
          final lesson = lessons[index];
          final trans = lesson.translationFor(locale);
          final isDone = progress.completedLessonIds.contains(lesson.id);

          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _openLesson(context, lesson),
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
                            color: AppTheme.primaryIndigo.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            context.l10n.lessonProgress(lesson.position, total),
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
                        if (isDone)
                          const Icon(
                            Icons.check_circle,
                            color: AppTheme.successGreen,
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      trans.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      trans.explanation,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade700,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FilledButton.tonalIcon(
                        onPressed: () => _openLesson(context, lesson),
                        icon: const Icon(
                          Icons.arrow_forward,
                          size: 18,
                        ),
                        label: Text(
                          '${formatNumber(lesson.position, locale)} · ${context.l10n.startExercise}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
