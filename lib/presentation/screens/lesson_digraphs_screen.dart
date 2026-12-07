import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/data/models/lesson_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/quiz_screen.dart';
import 'package:my_app/presentation/widgets/vocab_row.dart';

/// Lesson 5: Compound Letters / Digraphs (SH, CH, TH, PH, WH, CK, NG).
class LessonDigraphsScreen extends ConsumerWidget {
  const LessonDigraphsScreen({super.key, required this.lesson});

  final LessonModel lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider).languageCode;
    final settings = ref.watch(learningSettingsProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final audioSvc = ref.read(hiveAudioServiceProvider);
    final trans = lesson.translationFor(locale);
    final items =
        ref.read(lessonRepositoryProvider).getVocabulary(lessonId: lesson.id);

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
          for (final item in items)
            VocabRow(
              item: item,
              showPronunciation: settings.showPronunciation,
              showTranslation: settings.showTranslation,
              isAudioCached: audioSvc.hasCachedAudio(
                lang: 'en',
                accent: settings.accent,
                text: item.wordEn,
              ),
              onSpeak: () async {
                await audioSvc.speakEnglish(
                  item.wordEn,
                  british: settings.isBritish,
                  isOnline: isOnline,
                );
                ref.read(audioCacheStatsProvider.notifier).state =
                    audioSvc.getStats();
              },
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
