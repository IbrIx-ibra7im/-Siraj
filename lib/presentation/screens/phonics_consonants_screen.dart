import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';

/// Phonics Level 4: Consonants & linking consonants with vowels (A, E, I, O, U).
class PhonicsConsonantsScreen extends ConsumerStatefulWidget {
  const PhonicsConsonantsScreen({super.key, this.levelNumber = 4});

  final int levelNumber;

  @override
  ConsumerState<PhonicsConsonantsScreen> createState() =>
      _PhonicsConsonantsScreenState();
}

class _PhonicsConsonantsScreenState
    extends ConsumerState<PhonicsConsonantsScreen> {
  static const _vowels = ['A', 'E', 'I', 'O', 'U'];

  int _selectedIndex = 0;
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
    final repo = ref.read(phonicsRepositoryProvider);
    final consonants = repo.getConsonants();
    final settings = ref.watch(learningSettingsProvider);
    final progress = ref.watch(progressProvider);
    final levelCompleted = progress.isLevelCompleted(widget.levelNumber);
    final active = consonants[_selectedIndex];
    final linkedSyllable = repo.findSyllable(active.letter, _selectedVowel);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(context.l10n.consonantsLessonTitle),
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

          // Spotlight Consonant Card
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryIndigo,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${active.letter}${active.letter.toLowerCase()}',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${context.l10n.letterSoundLabel}: ${ltr(active.soundSymbol)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${context.l10n.arabicApproxLabel}: ${active.approxAr}',
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${context.l10n.exampleWordLabel}: ${ltr(active.sampleWord)} (${active.sampleMeaningAr})',
                              style: const TextStyle(
                                color: AppTheme.accentTeal,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsetsDirectional.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${context.l10n.howToPronounceLabel}: ${active.guideAr}',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _speak(active.speakText),
                        icon: const Icon(Icons.volume_up, size: 18),
                        label: Text(context.l10n.letterSoundLabel),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _repeat(active.speakText),
                        icon: const Icon(Icons.replay, size: 18),
                        label: Text(context.l10n.repeatListenBtn),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => _speak(active.sampleWord),
                        icon: const Icon(Icons.menu_book_outlined, size: 18),
                        label: Text(ltr(active.sampleWord)),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  // Linking consonant with A E I O U
                  Text(
                    context.l10n.blendingSubtitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final v in _vowels)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 3,
                            ),
                            child: ChoiceChip(
                              label: Text(
                                '${active.letter}$v',
                                textDirection: TextDirection.ltr,
                              ),
                              selected: _selectedVowel == v,
                              onSelected: (_) {
                                setState(() => _selectedVowel = v);
                                final match = repo.findSyllable(
                                  active.letter,
                                  v,
                                );
                                _speak(
                                  match?.speakText ??
                                      '${active.letter}$v'.toLowerCase(),
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsetsDirectional.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.warningAmber.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          '${active.letter} + $_selectedVowel = ${active.letter}$_selectedVowel',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                        const Spacer(),
                        if (linkedSyllable != null)
                          Text(
                            linkedSyllable.approxAr,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // All 21 Consonants selector grid
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < consonants.length; i++)
                ChoiceChip(
                  label: Text(
                    '${consonants[i].letter} ${consonants[i].soundSymbol}',
                    textDirection: TextDirection.ltr,
                  ),
                  selected: _selectedIndex == i,
                  onSelected: (_) {
                    setState(() => _selectedIndex = i);
                    _speak(consonants[i].speakText);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
