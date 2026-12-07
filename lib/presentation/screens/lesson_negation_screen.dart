import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/data/models/lesson_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/quiz_screen.dart';

class _NegationExample {
  const _NegationExample({
    required this.rule,
    required this.affirmative,
    required this.negative,
    required this.arabicMeaning,
  });

  final String rule;
  final String affirmative;
  final String negative;
  final String arabicMeaning;
}

/// Lesson 6: Negation in English (`not`, `don't`, `doesn't`, `didn't`).
class LessonNegationScreen extends ConsumerWidget {
  const LessonNegationScreen({super.key, required this.lesson});

  final LessonModel lesson;

  static const _examples = [
    _NegationExample(
      rule: "I / You / We / They -> don't",
      affirmative: 'I know',
      negative: "I don't know",
      arabicMeaning: 'أنا لا أعرف',
    ),
    _NegationExample(
      rule: "He / She / It -> doesn't",
      affirmative: 'He likes apples',
      negative: "He doesn't like apples",
      arabicMeaning: 'هو لا يحب التفاح',
    ),
    _NegationExample(
      rule: 'is / are / am + not',
      affirmative: 'She is ready',
      negative: 'She is not ready',
      arabicMeaning: 'هي ليست مستعدة',
    ),
    _NegationExample(
      rule: "Past -> didn't + base verb",
      affirmative: 'They went home',
      negative: "They didn't go home",
      arabicMeaning: 'هم لم يذهبوا إلى البيت',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider).languageCode;
    final settings = ref.watch(learningSettingsProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final audioSvc = ref.read(hiveAudioServiceProvider);
    final trans = lesson.translationFor(locale);

    Future<void> speak(String text) async {
      await audioSvc.speakEnglish(
        text,
        british: settings.isBritish,
        isOnline: isOnline,
      );
      ref.read(audioCacheStatsProvider.notifier).state = audioSvc.getStats();
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(trans.title),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Text(trans.explanation),
            ),
          ),
          const SizedBox(height: 8),
          for (final ex in _examples)
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Chip(
                      label: Text(
                        ex.rule,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          color: AppTheme.primaryIndigo,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.affirmativeLabel,
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              Text(
                                ex.affirmative,
                                textDirection: TextDirection.ltr,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.volume_up),
                          onPressed: () => speak(ex.affirmative),
                        ),
                      ],
                    ),
                    const Divider(),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.negativeLabel,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: AppTheme.errorRed),
                              ),
                              Text(
                                ex.negative,
                                textDirection: TextDirection.ltr,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.errorRed,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(ex.arabicMeaning),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.volume_up),
                          onPressed: () => speak(ex.negative),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => QuizScreen(
                    lessonId: lesson.id,
                    lessonTitle: trans.title,
                  ),
                ),
              );
            },
            child: Text(context.l10n.startExercise),
          ),
        ],
      ),
    );
  }
}
