import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/phonics_models.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/widgets/vowel_harakat_guide_card.dart';

/// Phonics Levels 3 & 7: Vowels (A · E · I · O · U) — Short vs Long Vowels
/// with audio, examples, slow speed toggle, and sound distinguishing drill.
class PhonicsVowelsScreen extends ConsumerStatefulWidget {
  const PhonicsVowelsScreen({
    super.key,
    this.levelNumber = 3,
    this.focusLongVowels = false,
  });

  final int levelNumber;
  final bool focusLongVowels;

  @override
  ConsumerState<PhonicsVowelsScreen> createState() =>
      _PhonicsVowelsScreenState();
}

class _VowelContrastQuestion {
  const _VowelContrastQuestion({
    required this.word,
    required this.vowelLetter,
    required this.isLong,
  });

  final String word;
  final String vowelLetter;
  final bool isLong;
}

class _PhonicsVowelsScreenState extends ConsumerState<PhonicsVowelsScreen> {
  int _selectedVowelIndex = 0;
  int _drillIndex = 0;
  bool? _selectedIsLong;
  bool? _isCorrect;

  Future<void> _speak(String text, {bool? slow}) async {
    final settings = ref.read(learningSettingsProvider);
    final isOnline = ref.read(isOnlineProvider);
    final svc = ref.read(hiveAudioServiceProvider);
    await svc.speakEnglish(
      text,
      british: settings.isBritish,
      isOnline: isOnline,
      slow: slow,
    );
    ref.read(audioCacheStatsProvider.notifier).state = svc.getStats();
  }

  Future<void> _repeat(String text) async {
    await _speak(text);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    await _speak(text);
  }

  List<_VowelContrastQuestion> _buildQuestions(List<PhonicsVowelItem> vowels) {
    final list = <_VowelContrastQuestion>[];
    for (final v in vowels) {
      if (v.shortExamples.isNotEmpty) {
        list.add(
          _VowelContrastQuestion(
            word: v.shortExamples.first,
            vowelLetter: v.letter,
            isLong: false,
          ),
        );
      }
      if (v.longExamples.isNotEmpty) {
        list.add(
          _VowelContrastQuestion(
            word: v.longExamples.first,
            vowelLetter: v.letter,
            isLong: true,
          ),
        );
      }
    }
    if (widget.focusLongVowels) {
      list.sort((a, b) => (b.isLong ? 1 : 0).compareTo(a.isLong ? 1 : 0));
    }
    return list;
  }

  Future<void> _answerContrast(
    _VowelContrastQuestion question,
    bool pickLong,
  ) async {
    final correct = pickLong == question.isLong;
    setState(() {
      _selectedIsLong = pickLong;
      _isCorrect = correct;
    });
    if (correct) {
      await ref
          .read(progressProvider.notifier)
          .addDailyProgress(5, wordsDelta: 1, xpDelta: 10);
    }
  }

  Future<void> _completeLevel() async {
    await ref
        .read(progressProvider.notifier)
        .completePhonicsLevel(widget.levelNumber, xpReward: 35);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${context.l10n.levelLabel(widget.levelNumber)} · ${context.l10n.levelCompletedBadge}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vowels = ref.read(phonicsRepositoryProvider).getVowels();
    final settings = ref.watch(learningSettingsProvider);
    final progress = ref.watch(progressProvider);
    final levelCompleted = progress.isLevelCompleted(widget.levelNumber);
    final activeVowel = vowels[_selectedVowelIndex];
    final questions = _buildQuestions(vowels);
    final currentQ = questions[_drillIndex % questions.length];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.focusLongVowels
              ? '${context.l10n.levelLabel(widget.levelNumber)} · ${context.l10n.longVowelLabel}'
              : context.l10n.vowelsLessonTitle,
        ),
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
          // Top controls: Slow speed toggle + Complete level button
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                avatar: const Icon(Icons.slow_motion_video, size: 18),
                label: Text(
                  settings.slowAudioMode
                      ? context.l10n.slowAudioLabel
                      : context.l10n.normalAudioLabel,
                ),
                selected: settings.slowAudioMode,
                onSelected: (v) => ref
                    .read(learningSettingsProvider.notifier)
                    .setSlowAudioMode(v),
              ),
              FilledButton.tonalIcon(
                onPressed: levelCompleted ? null : _completeLevel,
                icon: Icon(
                  levelCompleted ? Icons.check_circle : Icons.flag_outlined,
                  size: 18,
                ),
                label: Text(
                  levelCompleted
                      ? context.l10n.levelCompletedBadge
                      : context.l10n.completeLevelBtn,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          VowelHarakatGuideCard(
            onSpeak: (text) => _speak(text),
          ),
          const SizedBox(height: 12),

          // A - E - I - O - U selector
          Row(
            children: [
              for (var i = 0; i < vowels.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(horizontal: 3),
                    child: ChoiceChip(
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(
                          vowels[i].letter,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      selected: _selectedVowelIndex == i,
                      onSelected: (_) {
                        setState(() => _selectedVowelIndex = i);
                        _speak(vowels[i].shortSpeakText);
                      },
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Short Vowel Card
          _VowelVariantCard(
            badge: context.l10n.shortVowelLabel,
            accentColor: AppTheme.accentTeal,
            vowelLetter: activeVowel.letter,
            soundSymbol: activeVowel.shortSound,
            approxAr: activeVowel.shortApproxAr,
            examples: activeVowel.shortExamples,
            highlighted: !widget.focusLongVowels,
            onPlaySound: () => _speak(activeVowel.shortSpeakText),
            onRepeat: () => _repeat(activeVowel.shortSpeakText),
            onPlayExample: (w) => _speak(w),
          ),
          const SizedBox(height: 8),

          // Long Vowel Card
          _VowelVariantCard(
            badge: context.l10n.longVowelLabel,
            accentColor: AppTheme.warningAmber,
            vowelLetter: activeVowel.letter,
            soundSymbol: activeVowel.longSound,
            approxAr: activeVowel.longApproxAr,
            examples: activeVowel.longExamples,
            highlighted: widget.focusLongVowels,
            onPlaySound: () => _speak(activeVowel.longSpeakText),
            onRepeat: () => _repeat(activeVowel.longSpeakText),
            onPlayExample: (w) => _speak(w),
          ),
          const SizedBox(height: 14),

          // Interactive Short vs Long Distinguishing Practice
          Card(
            color: AppTheme.primaryIndigo.withValues(alpha: 0.04),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.l10n.distinguishSoundsPrompt,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${ltr(currentQ.word)}  (${currentQ.vowelLetter})',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryDark,
                              ),
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => _speak(currentQ.word),
                        icon: const Icon(Icons.volume_up),
                        label: Text(context.l10n.pronounceBtn),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _answerContrast(currentQ, false),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: _selectedIsLong == false
                                ? ((_isCorrect ?? false)
                                    ? AppTheme.successGreen
                                        .withValues(alpha: 0.14)
                                    : AppTheme.errorRed.withValues(alpha: 0.14))
                                : null,
                          ),
                          child: Text(context.l10n.shortVowelLabel),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _answerContrast(currentQ, true),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: _selectedIsLong == true
                                ? ((_isCorrect ?? false)
                                    ? AppTheme.successGreen
                                        .withValues(alpha: 0.14)
                                    : AppTheme.errorRed.withValues(alpha: 0.14))
                                : null,
                          ),
                          child: Text(context.l10n.longVowelLabel),
                        ),
                      ),
                    ],
                  ),
                  if (_isCorrect != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isCorrect!
                              ? context.l10n.correctAnswer
                              : context.l10n.wrongAnswer,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _isCorrect!
                                ? AppTheme.successGreen
                                : AppTheme.errorRed,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _drillIndex = (_drillIndex + 1) % questions.length;
                              _selectedIsLong = null;
                              _isCorrect = null;
                            });
                          },
                          icon: const Icon(Icons.arrow_forward),
                          label: Text(context.l10n.speakNewChallengeBtn),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VowelVariantCard extends StatelessWidget {
  const _VowelVariantCard({
    required this.badge,
    required this.accentColor,
    required this.vowelLetter,
    required this.soundSymbol,
    required this.approxAr,
    required this.examples,
    required this.highlighted,
    required this.onPlaySound,
    required this.onRepeat,
    required this.onPlayExample,
  });

  final String badge;
  final Color accentColor;
  final String vowelLetter;
  final String soundSymbol;
  final String approxAr;
  final List<String> examples;
  final bool highlighted;
  final VoidCallback onPlaySound;
  final VoidCallback onRepeat;
  final ValueChanged<String> onPlayExample;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: highlighted ? accentColor : AppTheme.cardBorder,
          width: highlighted ? 1.8 : 1,
        ),
      ),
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
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badge · $vowelLetter',
                    style: TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  ltr(soundSymbol),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('${context.l10n.arabicApproxLabel}: $approxAr'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: onPlaySound,
                  style: FilledButton.styleFrom(backgroundColor: accentColor),
                  icon: const Icon(Icons.volume_up, size: 18),
                  label: Text(context.l10n.letterSoundLabel),
                ),
                OutlinedButton.icon(
                  onPressed: onRepeat,
                  icon: const Icon(Icons.replay, size: 18),
                  label: Text(context.l10n.repeatListenBtn),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final ex in examples)
                  ActionChip(
                    avatar: const Icon(Icons.volume_up_outlined, size: 16),
                    label: Text(ex, textDirection: TextDirection.ltr),
                    onPressed: () => onPlayExample(ex),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
