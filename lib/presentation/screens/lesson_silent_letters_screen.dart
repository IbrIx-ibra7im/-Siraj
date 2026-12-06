import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/lesson_model.dart';
import 'package:my_app/data/models/silent_letter_model.dart';
import 'package:my_app/data/models/vocab_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/quiz_screen.dart';
import 'package:my_app/presentation/widgets/silent_word.dart';

/// Lesson 4: Silent Letters (Section 4.3, Pages 9–12):
/// - Uses `SilentWord` widget (grey + strikethrough on `silent_idx`)
/// - Shows US/UK Hive-cached audio buttons
/// - Displays rule condition, reason, examples, and exceptions in active locale
/// - Includes inline interactive letter tap test ("Test yourself") + full Quiz
class LessonSilentLettersScreen extends ConsumerStatefulWidget {
  const LessonSilentLettersScreen({super.key, required this.lesson});

  final LessonModel lesson;

  @override
  ConsumerState<LessonSilentLettersScreen> createState() =>
      _LessonSilentLettersScreenState();
}

class _LessonSilentLettersScreenState
    extends ConsumerState<LessonSilentLettersScreen> {
  int _selectedWordIdx = 0;
  int? _tappedLetterIdx;

  Future<void> _speak(String word, {required bool british}) async {
    final svc = ref.read(hiveAudioServiceProvider);
    final isOnline = ref.read(isOnlineProvider);
    await svc.speakEnglish(word, british: british, isOnline: isOnline);
    ref.read(audioCacheStatsProvider.notifier).state = svc.getStats();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).languageCode;
    final repo = ref.read(lessonRepositoryProvider);
    final trans = widget.lesson.translationFor(locale);
    final rules = repo.getSilentLetterRules();
    final words = repo.getVocabulary(lessonId: widget.lesson.id);

    final activeWord = words.isNotEmpty
        ? words[_selectedWordIdx.clamp(0, words.length - 1)]
        : const Vocab(
            id: 'silent-knife',
            lessonId: 'lesson-4-silent',
            wordEn: 'knife',
            translationAr: 'سكين',
            phonetic: '/naɪf/',
            pronunciationAr: 'نايف',
            silentIdx: [0],
            ruleId: 'rule-k',
          );

    SilentLetterRule? activeRule;
    for (final r in rules) {
      if (r.id == activeWord.ruleId) {
        activeRule = r;
        break;
      }
    }
    activeRule ??= rules.isNotEmpty ? rules.first : null;
    final ruleTrans = activeRule?.translationFor(locale);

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
          // Featured SilentWord Card (matches Page 11 mockup)
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(20),
              child: Column(
                children: [
                  if (activeRule != null)
                    Text(
                      '${context.l10n.ruleLabel}: ${ltr(activeRule.pattern.toUpperCase())}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.primaryIndigo,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  const SizedBox(height: 8),
                  SilentWord(
                    word: activeWord.wordEn,
                    silent: activeWord.silentSet,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${activeWord.pronunciationAr} · ${ltr(activeWord.phonetic)} · ${activeWord.translationAr}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade700,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () =>
                            _speak(activeWord.wordEn, british: false),
                        icon: const Icon(Icons.volume_up, size: 18),
                        label: Text(context.l10n.usAccentBtn),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () =>
                            _speak(activeWord.wordEn, british: true),
                        icon: const Icon(Icons.volume_up, size: 18),
                        label: Text(context.l10n.ukAccentBtn),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Word selector strip
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
            child: Row(
              children: [
                for (var i = 0; i < words.length; i++)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(
                        words[i].wordEn,
                        textDirection: TextDirection.ltr,
                      ),
                      selected: _selectedWordIdx == i,
                      onSelected: (_) => setState(() {
                        _selectedWordIdx = i;
                        _tappedLetterIdx = null;
                      }),
                    ),
                  ),
              ],
            ),
          ),

          // Condition & Reason Card
          if (ruleTrans != null)
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.conditionLabel,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryIndigo,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(ruleTrans.condition),
                    if (ruleTrans.reason.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        '${context.l10n.reasonLabel}: ${ruleTrans.reason}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    if (ruleTrans.exceptions != '—') ...[
                      const SizedBox(height: 6),
                      Text(
                        '${context.l10n.exceptionsLabel}: ${ltr(ruleTrans.exceptions)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.warningAmber,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

          // Inline "Test yourself" — Tap the silent letter in active word (Page 11 mockup)
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.testYourselfTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(context.l10n.silentExerciseListenTap),
                  const SizedBox(height: 12),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Wrap(
                      spacing: 8,
                      children: [
                        for (var i = 0; i < activeWord.wordEn.length; i++)
                          ChoiceChip(
                            label: Text(
                              activeWord.wordEn[i].toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            selected: _tappedLetterIdx == i,
                            selectedColor: activeWord.silentSet.contains(i)
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            onSelected: (_) =>
                                setState(() => _tappedLetterIdx = i),
                          ),
                      ],
                    ),
                  ),
                  if (_tappedLetterIdx != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      activeWord.silentSet.contains(_tappedLetterIdx)
                          ? context.l10n.correctAnswer
                          : context.l10n.wrongAnswer,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: activeWord.silentSet.contains(_tappedLetterIdx)
                            ? AppTheme.successGreen
                            : AppTheme.errorRed,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Full Rules & Exceptions Reference (Pages 9–10)
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.rulesTableTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  for (final rule in rules) ...[
                    ListTile(
                      contentPadding: EdgeInsetsDirectional.zero,
                      leading: CircleAvatar(
                        backgroundColor:
                            AppTheme.primaryIndigo.withValues(alpha: 0.1),
                        child: Text(
                          rule.silentLetter,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            color: AppTheme.primaryIndigo,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(rule.translationFor(locale).condition),
                      subtitle: Text(
                        '${context.l10n.examplesLabel}: ${ltr(rule.examples.join(' · '))}\n'
                        '${context.l10n.exceptionsLabel}: ${ltr(rule.translationFor(locale).exceptions)}',
                      ),
                    ),
                    const Divider(),
                  ],
                ],
              ),
            ),
          ),

          // Learner Notes (Page 10)
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.learnerNotesTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text('1. ${context.l10n.learnerNote1}'),
                  const SizedBox(height: 6),
                  Text('2. ${context.l10n.learnerNote2}'),
                  const SizedBox(height: 6),
                  Text('3. ${context.l10n.learnerNote3}'),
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
