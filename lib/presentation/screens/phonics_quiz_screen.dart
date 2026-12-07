import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';

enum PhonicsExerciseType {
  chooseSoundForLetter,
  listenChooseLetter,
  assembleSyllable,
  buildWordFromLetters,
  fillMissingLetter,
  matchWordWithPicture,
  listenAndTypeWord,
  distinguishSimilarSounds,
}

class _PhonicsTask {
  const _PhonicsTask({
    required this.type,
    required this.displayTarget,
    required this.speakPrompt,
    required this.options,
    required this.correctAnswer,
  });

  final PhonicsExerciseType type;
  final String displayTarget;
  final String speakPrompt;
  final List<String> options;
  final String correctAnswer;
}

/// Comprehensive 8-type interactive Phonics quiz screen covering:
/// 1) Choose letter sound, 2) Listen & pick letter, 3) Syllable assembly,
/// 4) Word building, 5) Missing letter, 6) Picture-word match,
/// 7) Listen & write word, 8) Similar sound contrast.
class PhonicsQuizScreen extends ConsumerStatefulWidget {
  const PhonicsQuizScreen({
    super.key,
    this.lessonId = 'phonics_master_quiz',
  });

  final String lessonId;

  @override
  ConsumerState<PhonicsQuizScreen> createState() => _PhonicsQuizScreenState();
}

class _PhonicsQuizScreenState extends ConsumerState<PhonicsQuizScreen> {
  static const List<_PhonicsTask> _tasks = [
    _PhonicsTask(
      type: PhonicsExerciseType.chooseSoundForLetter,
      displayTarget: 'A',
      speakPrompt: 'ah',
      options: ['/æ/ (أَ)', '/b/ (بْ)', '/t/ (تْ)', '/s/ (سْ)'],
      correctAnswer: '/æ/ (أَ)',
    ),
    _PhonicsTask(
      type: PhonicsExerciseType.listenChooseLetter,
      displayTarget: '🔊',
      speakPrompt: 'mmm',
      options: ['M', 'S', 'B', 'T'],
      correctAnswer: 'M',
    ),
    _PhonicsTask(
      type: PhonicsExerciseType.assembleSyllable,
      displayTarget: 'BA',
      speakPrompt: 'bah',
      options: ['B', 'M', 'S', 'A', 'E', 'I'],
      correctAnswer: 'BA',
    ),
    _PhonicsTask(
      type: PhonicsExerciseType.buildWordFromLetters,
      displayTarget: '🐱 قطة',
      speakPrompt: 'cat',
      options: ['T', 'A', 'C', 'P'],
      correctAnswer: 'CAT',
    ),
    _PhonicsTask(
      type: PhonicsExerciseType.fillMissingLetter,
      displayTarget: 'S _ N  (☀️ شمس)',
      speakPrompt: 'sun',
      options: ['U', 'A', 'I', 'O'],
      correctAnswer: 'U',
    ),
    _PhonicsTask(
      type: PhonicsExerciseType.matchWordWithPicture,
      displayTarget: '🐶 كلب',
      speakPrompt: 'dog',
      options: ['CAT', 'DOG', 'PEN', 'BED'],
      correctAnswer: 'DOG',
    ),
    _PhonicsTask(
      type: PhonicsExerciseType.listenAndTypeWord,
      displayTarget: '🎧',
      speakPrompt: 'pen',
      options: [],
      correctAnswer: 'PEN',
    ),
    _PhonicsTask(
      type: PhonicsExerciseType.distinguishSimilarSounds,
      displayTarget: '🎧',
      speakPrompt: 'bat',
      options: ['BAT', 'PAT', 'MAT', 'SAT'],
      correctAnswer: 'BAT',
    ),
  ];

  int _index = 0;
  int _score = 0;
  bool _answered = false;
  bool _isCorrect = false;
  bool _finished = false;
  String? _selectedOption;
  final List<String> _assembledTiles = [];
  final TextEditingController _typingController = TextEditingController();

  @override
  void dispose() {
    _typingController.dispose();
    super.dispose();
  }

  Future<void> _speak(String text) async {
    final settings = ref.read(learningSettingsProvider);
    final isOnline = ref.read(isOnlineProvider);
    final svc = ref.read(hiveAudioServiceProvider);
    await svc.speakEnglish(
      text,
      british: settings.isBritish,
      isOnline: isOnline,
    );
    ref.read(audioCacheStatsProvider.notifier).state = svc.getStats();
  }

  String _promptForType(BuildContext context, PhonicsExerciseType type) {
    final l10n = context.l10n;
    switch (type) {
      case PhonicsExerciseType.chooseSoundForLetter:
        return l10n.chooseSoundForLetterPrompt;
      case PhonicsExerciseType.listenChooseLetter:
        return l10n.listenChooseLetterPrompt;
      case PhonicsExerciseType.assembleSyllable:
        return l10n.assembleSyllablePrompt;
      case PhonicsExerciseType.buildWordFromLetters:
        return l10n.buildYourWordLabel;
      case PhonicsExerciseType.fillMissingLetter:
        return l10n.fillMissingLetterPrompt;
      case PhonicsExerciseType.matchWordWithPicture:
        return l10n.matchPicturePrompt;
      case PhonicsExerciseType.listenAndTypeWord:
        return l10n.typeWhatYouHearHint;
      case PhonicsExerciseType.distinguishSimilarSounds:
        return l10n.distinguishSoundsPrompt;
    }
  }

  void _submitChoice(String answer) {
    if (_answered) return;
    final current = _tasks[_index];
    final correct =
        answer.trim().toUpperCase() == current.correctAnswer.toUpperCase();
    setState(() {
      _answered = true;
      _selectedOption = answer;
      _isCorrect = correct;
      if (correct) _score++;
    });
  }

  void _tapAssembleTile(String tile, int targetLen) {
    if (_answered) return;
    setState(() {
      if (_assembledTiles.length < targetLen) {
        _assembledTiles.add(tile);
      }
      if (_assembledTiles.length == targetLen) {
        final joined = _assembledTiles.join();
        final current = _tasks[_index];
        _answered = true;
        _isCorrect = joined.toUpperCase() == current.correctAnswer.toUpperCase();
        if (_isCorrect) _score++;
      }
    });
  }

  Future<void> _nextTask() async {
    if (_index < _tasks.length - 1) {
      setState(() {
        _index++;
        _answered = false;
        _isCorrect = false;
        _selectedOption = null;
        _assembledTiles.clear();
        _typingController.clear();
      });
    } else {
      setState(() => _finished = true);
      await ref.read(progressProvider.notifier).recordQuizCompletion(
            lessonId: widget.lessonId,
            score: _score,
            total: _tasks.length,
          );
    }
  }

  void _retry() {
    setState(() {
      _index = 0;
      _score = 0;
      _answered = false;
      _isCorrect = false;
      _finished = false;
      _selectedOption = null;
      _assembledTiles.clear();
      _typingController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(learningSettingsProvider);

    if (_finished) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(context.l10n.phonicsQuizTitle),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      size: 64,
                      color: AppTheme.warningAmber,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.l10n.quizScoreResult(_score, _tasks.length),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: _retry,
                          child: Text(context.l10n.playAgain),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(context.l10n.done),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final current = _tasks[_index];
    final isAssemblyTask =
        current.type == PhonicsExerciseType.assembleSyllable ||
            current.type == PhonicsExerciseType.buildWordFromLetters;
    final isTypingTask = current.type == PhonicsExerciseType.listenAndTypeWord;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(context.l10n.phonicsQuizTitle),
        actions: [
          IconButton(
            tooltip: settings.slowAudioMode
                ? context.l10n.slowAudioLabel
                : context.l10n.normalAudioLabel,
            icon: Icon(
              settings.slowAudioMode ? Icons.speed : Icons.slow_motion_video,
              color: settings.slowAudioMode ? Colors.amberAccent : Colors.white,
            ),
            onPressed: () => ref
                .read(learningSettingsProvider.notifier)
                .setSlowAudioMode(!settings.slowAudioMode),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          LinearProgressIndicator(
            value: (_index + 1) / _tasks.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.questionProgress(_index + 1, _tasks.length),
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _promptForType(context, current.type),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!isAssemblyTask ||
                          current.type ==
                              PhonicsExerciseType.buildWordFromLetters)
                        Text(
                          current.displayTarget,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryIndigo,
                              ),
                        ),
                      const SizedBox(width: 12),
                      FilledButton.tonalIcon(
                        onPressed: () => _speak(current.speakPrompt),
                        icon: const Icon(Icons.volume_up),
                        label: Text(context.l10n.pronounceBtn),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          if (isAssemblyTask) ...[
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: Column(
                  children: [
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < current.correctAnswer.length; i++)
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppTheme.cardBorder),
                              ),
                              child: Text(
                                i < _assembledTiles.length
                                    ? _assembledTiles[i]
                                    : '_',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final tile in current.options)
                            ActionChip(
                              label: Text(
                                tile,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onPressed: _answered
                                  ? null
                                  : () => _tapAssembleTile(
                                        tile,
                                        current.correctAnswer.length,
                                      ),
                            ),
                        ],
                      ),
                    ),
                    if (!_answered && _assembledTiles.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _assembledTiles.clear()),
                        icon: const Icon(Icons.refresh, size: 18),
                        label: Text(context.l10n.resetWordBtn),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ] else if (isTypingTask) ...[
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _typingController,
                      enabled: !_answered,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        hintText: context.l10n.typeWhatYouHearHint,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _answered
                          ? null
                          : () => _submitChoice(_typingController.text),
                      child: Text(context.l10n.checkAnswerBtn),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            for (final opt in current.options)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: _answered ? null : () => _submitChoice(opt),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    backgroundColor: _answered
                        ? (opt == current.correctAnswer
                            ? AppTheme.successGreen.withValues(alpha: 0.14)
                            : (_selectedOption == opt
                                ? AppTheme.errorRed.withValues(alpha: 0.14)
                                : null))
                        : null,
                  ),
                  child: Text(
                    ltr(opt),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],

          if (_answered) ...[
            const SizedBox(height: 12),
            Card(
              color: _isCorrect
                  ? AppTheme.successGreen.withValues(alpha: 0.1)
                  : AppTheme.errorRed.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(14),
                child: Row(
                  children: [
                    Icon(
                      _isCorrect ? Icons.check_circle : Icons.cancel,
                      color:
                          _isCorrect ? AppTheme.successGreen : AppTheme.errorRed,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _isCorrect
                            ? context.l10n.correctAnswer
                            : '${context.l10n.wrongAnswer} (${ltr(current.correctAnswer)})',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _isCorrect
                              ? AppTheme.successGreen
                              : AppTheme.errorRed,
                        ),
                      ),
                    ),
                    FilledButton(
                      onPressed: _nextTask,
                      child: Text(
                        _index == _tasks.length - 1
                            ? context.l10n.finishQuiz
                            : context.l10n.nextQuestion,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
