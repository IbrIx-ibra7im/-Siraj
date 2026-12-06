import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/data/models/lesson_model.dart';
import 'package:my_app/data/models/vocab_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/quiz_screen.dart';
import 'package:my_app/presentation/widgets/interactive_sentence.dart';

/// Matches the Lesson 3 · Fruits mockups (Pages 1 & 5):
/// - Independent Explanation Language switcher (العربية / English) + Read Aloud
/// - Word card with phonetic, Arabic translation, US & UK Hive-cached audio buttons
/// - Interactive example sentence with tap-any-word-to-translate & Show/Hide translation toggle
/// - Inline Quiz card + "Start exercise" button
class LessonFruitsScreen extends ConsumerStatefulWidget {
  const LessonFruitsScreen({super.key, required this.lesson});

  final LessonModel lesson;

  @override
  ConsumerState<LessonFruitsScreen> createState() => _LessonFruitsScreenState();
}

class _LessonFruitsScreenState extends ConsumerState<LessonFruitsScreen> {
  int _selectedVocabIndex = 0;
  bool _showSentenceTranslation = true;
  int? _inlineQuizSelected;

  Future<void> _speakWord(String word, {required bool british}) async {
    final svc = ref.read(hiveAudioServiceProvider);
    final isOnline = ref.read(isOnlineProvider);
    await svc.speakEnglish(word, british: british, isOnline: isOnline);
    ref.read(audioCacheStatsProvider.notifier).state = svc.getStats();
  }

  @override
  Widget build(BuildContext context) {
    final uiLocale = ref.watch(localeProvider).languageCode;
    final settings = ref.watch(learningSettingsProvider);
    final settingsCtrl = ref.read(learningSettingsProvider.notifier);
    final isOnline = ref.watch(isOnlineProvider);

    final lessonUiTrans = widget.lesson.translationFor(uiLocale);
    final explanationTrans =
        widget.lesson.translationFor(settings.explanationLang);

    final fruits = ref
        .read(lessonRepositoryProvider)
        .getVocabulary(lessonId: widget.lesson.id)
        .where((v) => v.category == 'fruits')
        .toList();

    final currentWord = fruits.isNotEmpty
        ? fruits[_selectedVocabIndex.clamp(0, fruits.length - 1)]
        : const Vocab(
            id: 'vocab-apple',
            lessonId: 'lesson-3-fruits',
            wordEn: 'apple',
            translationAr: 'تفاحة',
            phonetic: '/ˈæp.əl/',
            pronunciationAr: 'آبل',
          );

    final example = currentWord.examples.isNotEmpty
        ? currentWord.examples.first
        : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(lessonUiTrans.title),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          // Explanation Card with independent Arabic / English toggle
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.l10n.explanationTitle,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (settings.readArabicAloud &&
                          settings.explanationLang == 'ar')
                        IconButton(
                          icon: const Icon(Icons.record_voice_over),
                          tooltip: context.l10n.readExplanationAloud,
                          onPressed: () async {
                            final svc = ref.read(hiveAudioServiceProvider);
                            await svc.speakArabicExplanation(
                              explanationTrans.explanation,
                              isOnline: isOnline,
                            );
                            ref.read(audioCacheStatsProvider.notifier).state =
                                svc.getStats();
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    explanationTrans.explanation,
                    textDirection: settings.explanationLang == 'ar'
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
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
                ],
              ),
            ),
          ),

          // Fruit selector chips
          if (fruits.length > 1)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
              child: Row(
                children: [
                  for (var i = 0; i < fruits.length; i++)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(
                          fruits[i].wordEn,
                          textDirection: TextDirection.ltr,
                        ),
                        selected: _selectedVocabIndex == i,
                        onSelected: (_) =>
                            setState(() => _selectedVocabIndex = i),
                      ),
                    ),
                ],
              ),
            ),

          // Main Vocabulary Card (apple / /ˈæp.əl/ / تفاحة + US / UK)
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(20),
              child: Column(
                children: [
                  Text(
                    currentWord.wordEn,
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: AppTheme.primaryDark,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currentWord.phonetic,
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentWord.translationAr,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () =>
                            _speakWord(currentWord.wordEn, british: false),
                        icon: const Icon(Icons.volume_up, size: 18),
                        label: Text(context.l10n.usAccentBtn),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () =>
                            _speakWord(currentWord.wordEn, british: true),
                        icon: const Icon(Icons.volume_up, size: 18),
                        label: Text(context.l10n.ukAccentBtn),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Interactive Sentence Card (Tap any word to translate + Show/Hide)
          if (example != null)
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InteractiveSentence(
                      sentenceEn: example.sentenceEn,
                      highlightWord: currentWord.wordEn,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.l10n.tapWordHint,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                    if (_showSentenceTranslation) ...[
                      const SizedBox(height: 10),
                      Text(
                        example.sentenceAr,
                        textDirection: TextDirection.rtl,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(context.l10n.showTranslation),
                          selected: _showSentenceTranslation,
                          onSelected: (_) =>
                              setState(() => _showSentenceTranslation = true),
                        ),
                        ChoiceChip(
                          label: Text(context.l10n.hideTranslation),
                          selected: !_showSentenceTranslation,
                          onSelected: (_) =>
                              setState(() => _showSentenceTranslation = false),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          // Inline Quick Quiz Card (Page 1 & 5 right mockup)
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.inlineQuizTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(context.l10n.inlineQuizQuestion),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (var i = 0; i < 3; i++)
                        () {
                          const opts = ['تفاحة', 'موزة', 'برتقالة'];
                          final isSelected = _inlineQuizSelected == i;
                          final isCorrect = i == 0;
                          return ChoiceChip(
                            label: Text(opts[i]),
                            selected: isSelected,
                            selectedColor: isCorrect
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            onSelected: (_) =>
                                setState(() => _inlineQuizSelected = i),
                          );
                        }(),
                    ],
                  ),
                  if (_inlineQuizSelected != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _inlineQuizSelected == 0
                          ? context.l10n.correctAnswer
                          : context.l10n.wrongAnswer,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _inlineQuizSelected == 0
                            ? AppTheme.successGreen
                            : AppTheme.errorRed,
                      ),
                    ),
                  ],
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
                    lessonId: widget.lesson.id,
                    lessonTitle: lessonUiTrans.title,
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
