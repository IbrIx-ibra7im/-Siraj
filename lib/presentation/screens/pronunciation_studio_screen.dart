import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/data/models/vocab_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/widgets/vocab_row.dart';

/// Dedicated Pronunciation Studio ("نُطق") accessible from the prominent center
/// button in the bottom navigation bar. Works 100% offline via Hive audio cache.
class PronunciationStudioScreen extends ConsumerStatefulWidget {
  const PronunciationStudioScreen({super.key});

  @override
  ConsumerState<PronunciationStudioScreen> createState() =>
      _PronunciationStudioScreenState();
}

class _PronunciationStudioScreenState
    extends ConsumerState<PronunciationStudioScreen> {
  final _random = Random();
  late List<Vocab> _pool;
  late List<Vocab> _choices;
  late Vocab _target;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _pool = ref
        .read(lessonRepositoryProvider)
        .getVocabulary()
        .where((v) => !v.id.startsWith('tok-'))
        .toList();
    _generateChallenge();
  }

  void _generateChallenge() {
    if (_pool.length < 3) {
      _choices = _pool;
      _target = _pool.first;
      _selectedId = null;
      return;
    }
    final shuffled = List<Vocab>.from(_pool)..shuffle(_random);
    _choices = shuffled.take(3).toList();
    _target = _choices[_random.nextInt(_choices.length)];
    _selectedId = null;
  }

  Future<void> _speak(String word, {bool? british}) async {
    final svc = ref.read(hiveAudioServiceProvider);
    final settings = ref.read(learningSettingsProvider);
    final isOnline = ref.read(isOnlineProvider);
    await svc.speakEnglish(
      word,
      british: british ?? settings.isBritish,
      isOnline: isOnline,
    );
    ref.read(audioCacheStatsProvider.notifier).state = svc.getStats();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(learningSettingsProvider);
    final settingsCtrl = ref.read(learningSettingsProvider.notifier);
    final audioSvc = ref.read(hiveAudioServiceProvider);

    final contrastPairs = [
      ('pen', 'book'),
      ('ship', 'chair'),
      ('think', 'this'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.speakStudioTitle),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.speakStudioSubtitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(context.l10n.usAccentBtn),
                        selected: settings.accent == 'us',
                        onSelected: (_) => settingsCtrl.setAccent('us'),
                      ),
                      ChoiceChip(
                        label: Text(context.l10n.ukAccentBtn),
                        selected: settings.accent == 'uk',
                        onSelected: (_) => settingsCtrl.setAccent('uk'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Listening Challenge Card
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.speakChallengeTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryIndigo,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(context.l10n.speakChallengePrompt),
                  const SizedBox(height: 12),
                  Center(
                    child: FilledButton.icon(
                      onPressed: () => _speak(_target.wordEn),
                      icon: const Icon(Icons.mic),
                      label: Text(context.l10n.listenBtn),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final choice in _choices)
                        ChoiceChip(
                          label: Text(
                            choice.wordEn,
                            textDirection: TextDirection.ltr,
                          ),
                          selected: _selectedId == choice.id,
                          selectedColor: choice.id == _target.id
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          onSelected: (_) async {
                            setState(() => _selectedId = choice.id);
                            if (choice.id == _target.id) {
                              await ref
                                  .read(progressProvider.notifier)
                                  .addDailyProgress(5, xpDelta: 10);
                            }
                          },
                        ),
                    ],
                  ),
                  if (_selectedId != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedId == _target.id
                              ? context.l10n.correctAnswer
                              : context.l10n.wrongAnswer,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _selectedId == _target.id
                                ? AppTheme.successGreen
                                : AppTheme.errorRed,
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(_generateChallenge),
                          child: Text(context.l10n.speakNewChallengeBtn),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Sound Contrast Practice
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 8, bottom: 4),
            child: Text(
              context.l10n.speakCompareSoundsTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          for (final pair in contrastPairs)
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _speak(pair.$1),
                        icon: const Icon(Icons.volume_up),
                        label: Text(pair.$1, textDirection: TextDirection.ltr),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _speak(pair.$2),
                        icon: const Icon(Icons.volume_up),
                        label: Text(pair.$2, textDirection: TextDirection.ltr),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 8),
          for (final v in _pool.take(6))
            VocabRow(
              item: v,
              showPronunciation: true,
              showTranslation: true,
              isAudioCached: audioSvc.hasCachedAudio(
                lang: 'en',
                accent: settings.accent,
                text: v.wordEn,
              ),
              onSpeak: () => _speak(v.wordEn),
            ),
        ],
      ),
    );
  }
}
