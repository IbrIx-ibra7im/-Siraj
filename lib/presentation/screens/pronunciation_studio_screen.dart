import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/vocab_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/widgets/speaker_voice_selector.dart';
import 'package:my_app/presentation/widgets/vocab_row.dart';

/// Dedicated Pronunciation Studio ("نُطق") accessible from the prominent center
/// button in the bottom navigation bar. Lets users type ANY word/sentence to
/// pronounce in US/UK accents, looks up its meaning in Hive, and caches audio offline.
class PronunciationStudioScreen extends ConsumerStatefulWidget {
  const PronunciationStudioScreen({super.key});

  @override
  ConsumerState<PronunciationStudioScreen> createState() =>
      _PronunciationStudioScreenState();
}

class _PronunciationStudioScreenState
    extends ConsumerState<PronunciationStudioScreen> {
  final _wordCtrl = TextEditingController();
  final _random = Random();
  late List<Vocab> _pool;
  late List<Vocab> _choices;
  late Vocab _target;
  String? _selectedId;
  Vocab? _typedMatch;
  List<String> _recentWords = [];

  @override
  void initState() {
    super.initState();
    _pool = ref
        .read(lessonRepositoryProvider)
        .getVocabulary()
        .where((v) => !v.id.startsWith('tok-'))
        .toList();
    final savedRecent =
        ref.read(settingsBoxProvider).get('recent_spoken_words') as List?;
    _recentWords = savedRecent?.cast<String>() ?? <String>[];
    _generateChallenge();
  }

  @override
  void dispose() {
    _wordCtrl.dispose();
    super.dispose();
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

  Future<void> _pronounceTypedWord({bool? british}) async {
    final text = _wordCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.enterWordPrompt)),
      );
      return;
    }

    final isOnline = ref.read(isOnlineProvider);
    final lookup = await ref
        .read(dictionaryRepositoryProvider)
        .lookupWord(text, isOnline: isOnline);

    final updated = [
      text,
      ..._recentWords.where((w) => w.toLowerCase() != text.toLowerCase()),
    ].take(8).toList();

    setState(() {
      _typedMatch = lookup.vocab;
      _recentWords = updated;
    });

    await _speak(text, british: british);
    await ref.read(settingsBoxProvider).put('recent_spoken_words', updated);
    await ref.read(progressProvider.notifier).addDailyProgress(2, xpDelta: 5);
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
          // Type any word or sentence to pronounce card
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.l10n.typeWordToSpeakTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryIndigo,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.speakStudioSubtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _wordCtrl,
                    textDirection: TextDirection.ltr,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _pronounceTypedWord(),
                    decoration: InputDecoration(
                      hintText: context.l10n.typeWordToSpeakHint,
                      prefixIcon: const Icon(Icons.keyboard),
                      suffixIcon: _wordCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _wordCtrl.clear();
                                setState(() => _typedMatch = null);
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: AppTheme.surfaceBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _pronounceTypedWord(),
                        icon: const Icon(Icons.volume_up),
                        label: Text(context.l10n.pronounceBtn),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _pronounceTypedWord(british: false),
                        icon: const Icon(Icons.record_voice_over, size: 18),
                        label: Text(context.l10n.usAccentBtn),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _pronounceTypedWord(british: true),
                        icon: const Icon(Icons.record_voice_over, size: 18),
                        label: Text(context.l10n.ukAccentBtn),
                      ),
                    ],
                  ),
                  if (_typedMatch != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsetsDirectional.all(12),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${ltr(_typedMatch!.wordEn)} ${ltr(_typedMatch!.phonetic)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(_typedMatch!.translationAr),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.offline_pin,
                            color: AppTheme.accentTeal,
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_recentWords.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      context.l10n.recentSpokenWords,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final word in _recentWords)
                          InputChip(
                            avatar: const Icon(Icons.volume_up, size: 16),
                            label: Text(word, textDirection: TextDirection.ltr),
                            onPressed: () {
                              _wordCtrl.text = word;
                              _pronounceTypedWord();
                            },
                            onDeleted: () async {
                              final updated = _recentWords
                                  .where((w) => w != word)
                                  .toList();
                              setState(() => _recentWords = updated);
                              await ref
                                  .read(settingsBoxProvider)
                                  .put('recent_spoken_words', updated);
                            },
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Accent & Speaker Voice Card
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        context.l10n.englishAccent,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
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
                  const Divider(height: 24),
                  const SpeakerVoiceSelector(),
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
