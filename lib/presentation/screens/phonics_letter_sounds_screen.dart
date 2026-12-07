import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/alphabet_letter_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';

/// Dedicated section teaching the REAL reading sound of each of the 26 letters
/// (NOT the letter name — e.g. C -> /k/ as in Cat, W -> /w/ as in Water).
class PhonicsLetterSoundsScreen extends ConsumerStatefulWidget {
  const PhonicsLetterSoundsScreen({super.key, this.levelNumber = 2});

  final int levelNumber;

  @override
  ConsumerState<PhonicsLetterSoundsScreen> createState() =>
      _PhonicsLetterSoundsScreenState();
}

class _PhonicsLetterSoundsScreenState
    extends ConsumerState<PhonicsLetterSoundsScreen> {
  int _selectedIndex = 2; // Starts spotlighting 'C' (/k/, not 'See')
  int _drillIndex = 0;
  String? _pickedLetter;
  bool? _drillCorrect;

  Future<void> _speakSound(String text) async {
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

  Future<void> _repeatSound(String text) async {
    await _speakSound(text);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    await _speakSound(text);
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

  List<String> _optionsForDrill(
    List<AlphabetLetter> letters,
    AlphabetLetter target,
  ) {
    final opts = <String>[target.upper];
    for (final offset in [2, 5, 9]) {
      final candidate =
          letters[(letters.indexOf(target) + offset) % letters.length].upper;
      if (!opts.contains(candidate)) {
        opts.add(candidate);
      }
    }
    opts.sort();
    return opts;
  }

  Future<void> _answerDrill(AlphabetLetter target, String pick) async {
    final correct = pick == target.upper;
    setState(() {
      _pickedLetter = pick;
      _drillCorrect = correct;
    });
    if (correct) {
      await ref
          .read(progressProvider.notifier)
          .addDailyProgress(5, wordsDelta: 1, xpDelta: 10);
    }
  }

  @override
  Widget build(BuildContext context) {
    final letters = ref.read(lessonRepositoryProvider).getAlphabetLetters();
    final settings = ref.watch(learningSettingsProvider);
    final progress = ref.watch(progressProvider);
    final levelCompleted = progress.isLevelCompleted(widget.levelNumber);

    final active = letters[_selectedIndex.clamp(0, letters.length - 1)];
    final activeSpeak =
        active.soundSpeakText.isNotEmpty ? active.soundSpeakText : active.upper;

    // Focus sound-test drill on letters whose sound differs strongly from name
    final drillPool = letters
        .where((l) => const ['C', 'G', 'H', 'J', 'Q', 'W', 'Y', 'A', 'E', 'U']
            .contains(l.upper))
        .toList();
    final safePool = drillPool.isNotEmpty ? drillPool : letters;
    final drillTarget = safePool[_drillIndex % safePool.length];
    final drillOptions = _optionsForDrill(letters, drillTarget);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(context.l10n.letterSoundsSectionTitle),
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
          // Core educational warning: Reading uses LETTER SOUND, NOT letter name
          Container(
            padding: const EdgeInsetsDirectional.all(14),
            decoration: BoxDecoration(
              color: AppTheme.accentTeal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.accentTeal.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.graphic_eq, color: AppTheme.accentTeal),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.letterSoundsRuleBanner,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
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

          // Spotlight Card focused purely on Reading Sound (NOT Letter Name)
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          color: AppTheme.accentTeal,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${active.upper} ${active.lower}',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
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
                              context.l10n.soundFocusLabel,
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            Text(
                              '${ltr(active.letterSound)}  ·  ${active.soundApproxAr}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.accentTeal,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '${context.l10n.notLetterNamePrefix}:',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                Text(
                                  active.displayArabicName(settings.accent),
                                  style: TextStyle(
                                    color: AppTheme.errorRed,
                                    decoration: TextDecoration.lineThrough,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (active.pronunciationGuideAr.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsetsDirectional.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${context.l10n.howToPronounceLabel}: ${active.pronunciationGuideAr}',
                      ),
                    ),
                  ],
                  if (active.exampleWord.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsetsDirectional.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryIndigo.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          if (active.exampleEmoji.isNotEmpty) ...[
                            Text(
                              active.exampleEmoji,
                              style: const TextStyle(fontSize: 30),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: Text(
                              '${ltr(active.exampleWord)} — ${active.exampleMeaningAr}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: () =>
                                _speakSound(active.exampleWord.toLowerCase()),
                            icon: const Icon(Icons.volume_up),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _speakSound(activeSpeak),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.accentTeal,
                          ),
                          icon: const Icon(Icons.volume_up, size: 18),
                          label: Text(context.l10n.letterSoundLabel),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _repeatSound(activeSpeak),
                          icon: const Icon(Icons.replay, size: 18),
                          label: Text(context.l10n.repeatListenBtn),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          Text(
            context.l10n.quickSoundGridTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryIndigo,
                ),
          ),
          const SizedBox(height: 8),

          // Interactive 26-Letter Sound Grid (tap -> speaks reading sound!)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.05,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: letters.length,
            itemBuilder: (context, index) {
              final item = letters[index];
              final selected = index == _selectedIndex;
              final speakText = item.soundSpeakText.isNotEmpty
                  ? item.soundSpeakText
                  : item.upper;
              return Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: selected ? AppTheme.accentTeal : AppTheme.cardBorder,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    setState(() => _selectedIndex = index);
                    _speakSound(speakText);
                  },
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${item.upper}${item.lower}',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ltr(item.letterSound),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.accentTeal,
                          ),
                        ),
                        Text(
                          item.soundApproxAr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          // Quick Sound Listening Check (Hear Sound -> Pick Letter)
          Card(
            color: AppTheme.primaryIndigo.withValues(alpha: 0.04),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.l10n.soundTestPrompt,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.tonalIcon(
                    onPressed: () => _speakSound(
                      drillTarget.soundSpeakText.isNotEmpty
                          ? drillTarget.soundSpeakText
                          : drillTarget.upper,
                    ),
                    icon: const Icon(Icons.volume_up),
                    label: Text(
                      '${context.l10n.letterSoundLabel}: ${ltr(drillTarget.letterSound)} (${drillTarget.soundApproxAr})',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      children: [
                        for (final opt in drillOptions)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: OutlinedButton(
                                onPressed: () => _answerDrill(drillTarget, opt),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: _pickedLetter == opt
                                      ? ((_drillCorrect ?? false)
                                          ? AppTheme.successGreen
                                              .withValues(alpha: 0.14)
                                          : AppTheme.errorRed
                                              .withValues(alpha: 0.14))
                                      : null,
                                ),
                                child: Text(
                                  opt,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_drillCorrect != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _drillCorrect!
                              ? context.l10n.correctAnswer
                              : context.l10n.wrongAnswer,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _drillCorrect!
                                ? AppTheme.successGreen
                                : AppTheme.errorRed,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _drillIndex = (_drillIndex + 1) % safePool.length;
                              _pickedLetter = null;
                              _drillCorrect = null;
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
