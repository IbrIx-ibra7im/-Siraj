import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/phonics_models.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';

/// Phonics Levels 6 & 9: Step-by-step Word Building (C + A + T = CAT) and
/// Word Reading practice with phonetic breakdown, visual emoji, Arabic meaning,
/// and interactive letter assembly.
class WordBuildingScreen extends ConsumerStatefulWidget {
  const WordBuildingScreen({
    super.key,
    this.levelNumber = 6,
    this.wordReadingMode = false,
  });

  final int levelNumber;
  final bool wordReadingMode;

  @override
  ConsumerState<WordBuildingScreen> createState() => _WordBuildingScreenState();
}

class _WordBuildingScreenState extends ConsumerState<WordBuildingScreen> {
  int _selectedIndex = 0;
  final List<String> _builtParts = [];
  bool? _buildCorrect;
  bool _isBlending = false;

  List<String> _availableTiles(WordBuildingItem item) {
    final reversed = List<String>.from(item.parts.reversed);
    if (!reversed.contains('M') && !item.word.contains('M')) {
      reversed.add('M');
    } else if (!reversed.contains('S') && !item.word.contains('S')) {
      reversed.add('S');
    } else {
      reversed.add('R');
    }
    return reversed;
  }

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

  Future<void> _playStepByStep(WordBuildingItem item) async {
    if (_isBlending) return;
    setState(() => _isBlending = true);
    try {
      final settings = ref.read(learningSettingsProvider);
      final isOnline = ref.read(isOnlineProvider);
      final svc = ref.read(hiveAudioServiceProvider);
      await svc.speakWordBlendingSequence(
        partSounds: item.partSounds,
        fullWord: item.word.toLowerCase(),
        british: settings.isBritish,
        isOnline: isOnline,
      );
      ref.read(audioCacheStatsProvider.notifier).state = svc.getStats();
    } finally {
      if (mounted) {
        setState(() => _isBlending = false);
      }
    }
  }

  void _selectWord(int index) {
    setState(() {
      _selectedIndex = index;
      _builtParts.clear();
      _buildCorrect = null;
    });
  }

  Future<void> _tapTile(WordBuildingItem item, String tile, String sound) async {
    var justSolved = false;
    setState(() {
      if (_builtParts.length < item.parts.length) {
        _builtParts.add(tile);
      }
      if (_builtParts.length == item.parts.length) {
        final assembled = _builtParts.join();
        _buildCorrect = assembled == item.word;
        justSolved = _buildCorrect == true;
      } else {
        _buildCorrect = null;
      }
    });
    await _speak(sound, slow: true);
    if (justSolved) {
      await _speak(item.word.toLowerCase());
      await ref
          .read(progressProvider.notifier)
          .addDailyProgress(5, wordsDelta: 1, xpDelta: 15);
    }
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
    final items = widget.wordReadingMode
        ? repo.getWordBuildingItems()
        : repo.getWordBuildingItems(levelNumber: widget.levelNumber);
    final settings = ref.watch(learningSettingsProvider);
    final progress = ref.watch(progressProvider);
    final levelCompleted = progress.isLevelCompleted(widget.levelNumber);

    final safeItems = items.isNotEmpty ? items : repo.getWordBuildingItems();
    final active = safeItems[_selectedIndex.clamp(0, safeItems.length - 1)];
    final tiles = _availableTiles(active);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.wordReadingMode
              ? context.l10n.wordReadingTitle
              : context.l10n.wordBuildingTitle,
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

          // Active Word Card: Illustration, parts equation, Meaning & Step-by-Step audio
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 74,
                        height: 74,
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppTheme.cardBorder),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          active.emoji,
                          style: const TextStyle(fontSize: 40),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ltr(active.word),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryDark,
                                  ),
                            ),
                            if (active.phonetic.isNotEmpty)
                              Text(
                                ltr(active.phonetic),
                                style: const TextStyle(
                                  color: AppTheme.accentTeal,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            const SizedBox(height: 4),
                            Text(
                              active.meaningAr,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => _speak(active.word.toLowerCase()),
                        icon: const Icon(Icons.volume_up),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Parts Breakdown Equation (C + A + T = CAT)
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < active.parts.length; i++) ...[
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              final sound = i < active.partSounds.length &&
                                      active.partSounds[i].isNotEmpty
                                  ? active.partSounds[i]
                                  : active.parts[i];
                              _speak(sound, slow: true);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _isVowelPart(active.parts[i])
                                    ? AppTheme.warningAmber
                                        .withValues(alpha: 0.14)
                                    : AppTheme.primaryIndigo
                                        .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _isVowelPart(active.parts[i])
                                      ? AppTheme.warningAmber
                                      : AppTheme.primaryIndigo,
                                ),
                              ),
                              child: Text(
                                active.parts[i],
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: _isVowelPart(active.parts[i])
                                      ? AppTheme.warningAmber
                                      : AppTheme.primaryIndigo,
                                ),
                              ),
                            ),
                          ),
                          if (i < active.parts.length - 1)
                            const Text(
                              '+',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ],
                        const Text(
                          '=',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accentTeal,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            active.word,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed:
                            _isBlending ? null : () => _playStepByStep(active),
                        icon: const Icon(Icons.playlist_play, size: 20),
                        label: Text(context.l10n.playStepByStepBtn),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _speak(active.word.toLowerCase()),
                        icon: const Icon(Icons.volume_up, size: 18),
                        label: Text(context.l10n.pronounceBtn),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Interactive Student Word Builder
          Card(
            color: AppTheme.primaryIndigo.withValues(alpha: 0.04),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          context.l10n.buildYourWordLabel,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _builtParts.clear();
                            _buildCorrect = null;
                          });
                        },
                        icon: const Icon(Icons.refresh, size: 18),
                        label: Text(context.l10n.resetWordBtn),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _buildCorrect == null
                              ? AppTheme.cardBorder
                              : (_buildCorrect!
                                  ? AppTheme.successGreen
                                  : AppTheme.errorRed),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < active.parts.length; i++)
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                i < _builtParts.length ? _builtParts[i] : '_',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryDark,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tile in tiles)
                          ActionChip(
                            label: Text(
                              tile,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () {
                              final idx = active.parts.indexOf(tile);
                              final sound = idx >= 0 &&
                                      idx < active.partSounds.length &&
                                      active.partSounds[idx].isNotEmpty
                                  ? active.partSounds[idx]
                                  : tile;
                              _tapTile(active, tile, sound);
                            },
                          ),
                      ],
                    ),
                  ),
                  if (_buildCorrect != null) ...[
                    const SizedBox(height: 10),
                    Center(
                      child: Text(
                        _buildCorrect!
                            ? '${context.l10n.correctAnswer} · ${ltr(active.word)} (${active.meaningAr})'
                            : context.l10n.wrongAnswer,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _buildCorrect!
                              ? AppTheme.successGreen
                              : AppTheme.errorRed,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Word selector strip
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < safeItems.length; i++)
                ChoiceChip(
                  avatar: Text(safeItems[i].emoji),
                  label: Text(
                    safeItems[i].word,
                    textDirection: TextDirection.ltr,
                  ),
                  selected: _selectedIndex == i,
                  onSelected: (_) => _selectWord(i),
                ),
            ],
          ),
        ],
      ),
    );
  }

  bool _isVowelPart(String part) {
    const vowels = {'A', 'E', 'I', 'O', 'U', 'EE'};
    return vowels.contains(part.toUpperCase());
  }
}
