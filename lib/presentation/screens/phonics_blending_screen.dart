import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/phonics_models.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/widgets/vowel_harakat_guide_card.dart';

/// Phonics Level 5: Interactive Consonant × Vowel Blending Board
/// (B/F/M/S/T/C/D/H/L/N/P/R × A/E/I/O/U).
class PhonicsBlendingScreen extends ConsumerStatefulWidget {
  const PhonicsBlendingScreen({super.key, this.levelNumber = 5});

  final int levelNumber;

  @override
  ConsumerState<PhonicsBlendingScreen> createState() =>
      _PhonicsBlendingScreenState();
}

class _PhonicsBlendingScreenState extends ConsumerState<PhonicsBlendingScreen> {
  static const _vowels = ['A', 'E', 'I', 'O', 'U'];

  String _selectedConsonant = 'B';
  String _selectedVowel = 'A';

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

  Future<void> _repeat(String text) async {
    await _speak(text);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    await _speak(text);
  }

  Future<void> _completeLevel() async {
    await ref
        .read(progressProvider.notifier)
        .completePhonicsLevel(widget.levelNumber, xpReward: 40);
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
    final repo = ref.read(phonicsRepositoryProvider);
    final syllables = repo.getSyllables();
    final settings = ref.watch(learningSettingsProvider);
    final progress = ref.watch(progressProvider);
    final levelCompleted = progress.isLevelCompleted(widget.levelNumber);

    final consonants = <String>[];
    for (final s in syllables) {
      if (!consonants.contains(s.consonant)) {
        consonants.add(s.consonant);
      }
    }

    final active = repo.findSyllable(_selectedConsonant, _selectedVowel) ??
        PhonicsSyllable(
          consonant: _selectedConsonant,
          vowel: _selectedVowel,
          syllable: '$_selectedConsonant$_selectedVowel',
          speakText: '$_selectedConsonant$_selectedVowel'.toLowerCase(),
          approxAr: '',
          isRealWord: false,
          exampleWords: const [],
        );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(context.l10n.blendingTitle),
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
          // Educational disclaimer + slow toggle + complete button
          Container(
            padding: const EdgeInsetsDirectional.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.amber.shade200),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: AppTheme.warningAmber),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.blendingNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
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
            activeSyllable: active.syllable,
            onSpeak: _speak,
          ),
          const SizedBox(height: 12),

          // Color-Coded Active Syllable Spotlight
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _ColorLegendDot(
                        color: AppTheme.primaryIndigo,
                        label: context.l10n.consonantColorLabel,
                      ),
                      const SizedBox(width: 16),
                      _ColorLegendDot(
                        color: AppTheme.warningAmber,
                        label: context.l10n.vowelColorLabel,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _LetterBadge(
                            letter: active.consonant,
                            color: AppTheme.primaryIndigo,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '+',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          _LetterBadge(
                            letter: active.vowel,
                            color: AppTheme.warningAmber,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '=',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppTheme.cardBorder),
                            ),
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                                children: [
                                  TextSpan(
                                    text: active.consonant,
                                    style: const TextStyle(
                                      color: AppTheme.primaryIndigo,
                                    ),
                                  ),
                                  TextSpan(
                                    text: active.vowel,
                                    style: const TextStyle(
                                      color: AppTheme.warningAmber,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      '${context.l10n.arabicApproxLabel}: ${active.approxAr}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _speak(active.speakText),
                        icon: const Icon(Icons.volume_up, size: 18),
                        label: Text(context.l10n.pronounceBtn),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () => _repeat(active.speakText),
                        icon: const Icon(Icons.replay, size: 18),
                        label: Text(context.l10n.repeatListenBtn),
                      ),
                    ],
                  ),
                  if (active.exampleWords.isNotEmpty) ...[
                    const Divider(height: 22),
                    Text(
                      context.l10n.wordsWithPatternLabel,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final w in active.exampleWords)
                          ActionChip(
                            avatar:
                                const Icon(Icons.volume_up_outlined, size: 16),
                            label: Text(ltr(w)),
                            onPressed: () => _speak(w),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Interactive Matrix (Consonants × A E I O U)
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(12),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 44),
                        for (final v in _vowels)
                          Expanded(
                            child: Center(
                              child: Text(
                                v,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.warningAmber,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const Divider(),
                    for (final c in consonants)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 44,
                              child: Center(
                                child: Text(
                                  c,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryIndigo,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                            for (final v in _vowels)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  child: _MatrixCell(
                                    consonant: c,
                                    vowel: v,
                                    selected: _selectedConsonant == c &&
                                        _selectedVowel == v,
                                    onTap: () {
                                      setState(() {
                                        _selectedConsonant = c;
                                        _selectedVowel = v;
                                      });
                                      final cell = repo.findSyllable(c, v);
                                      _speak(
                                        cell?.speakText ?? '$c$v'.toLowerCase(),
                                      );
                                    },
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorLegendDot extends StatelessWidget {
  const _ColorLegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _LetterBadge extends StatelessWidget {
  const _LetterBadge({required this.letter, required this.color});

  final String letter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _MatrixCell extends StatelessWidget {
  const _MatrixCell({
    required this.consonant,
    required this.vowel,
    required this.selected,
    required this.onTap,
  });

  final String consonant;
  final String vowel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppTheme.primaryIndigo.withValues(alpha: 0.14)
          : AppTheme.surfaceBg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppTheme.primaryIndigo : AppTheme.cardBorder,
              width: selected ? 1.5 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              children: [
                TextSpan(
                  text: consonant,
                  style: const TextStyle(color: AppTheme.primaryIndigo),
                ),
                TextSpan(
                  text: vowel,
                  style: const TextStyle(color: AppTheme.warningAmber),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
