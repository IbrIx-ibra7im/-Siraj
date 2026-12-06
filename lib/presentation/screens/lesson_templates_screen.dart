import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/data/models/lesson_model.dart';
import 'package:my_app/data/models/vocab_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/quiz_screen.dart';
import 'package:my_app/presentation/widgets/vocab_row.dart';

/// Lesson 2: Three Content Templates (Section 4.2, Pages 7–9):
/// 1) Basic words (`word`) with category filters (All, Pronouns, Verbs, Prepositions)
/// 2) Verbs (`verb`) with two columns (Present vs Past) linked by `pair_id`
/// 3) Common Questions / Phrases (`phrase`)
/// Shared features: Show/Hide Pronunciation & Translation saved in Hive,
/// accent-aware Hive audio, and self-test Practice Mode counting toward daily progress.
class LessonTemplatesScreen extends ConsumerStatefulWidget {
  const LessonTemplatesScreen({super.key, required this.lesson});

  final LessonModel lesson;

  @override
  ConsumerState<LessonTemplatesScreen> createState() =>
      _LessonTemplatesScreenState();
}

class _LessonTemplatesScreenState extends ConsumerState<LessonTemplatesScreen> {
  String _categoryFilter = 'all';
  bool _practiceMode = false;
  final Set<String> _revealedIds = <String>{};

  Future<void> _speak(Vocab item) async {
    final svc = ref.read(hiveAudioServiceProvider);
    final settings = ref.read(learningSettingsProvider);
    final isOnline = ref.read(isOnlineProvider);
    await svc.speakEnglish(
      item.wordEn,
      british: settings.isBritish,
      remoteUrl: settings.isBritish ? item.audioUkUrl : item.audioUsUrl,
      isOnline: isOnline,
    );
    ref.read(audioCacheStatsProvider.notifier).state = svc.getStats();
  }

  Future<void> _revealItem(String id) async {
    if (_revealedIds.contains(id)) return;
    setState(() => _revealedIds.add(id));
    await ref.read(progressProvider.notifier).addDailyProgress(5);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.selfTestCompleted),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).languageCode;
    final settings = ref.watch(learningSettingsProvider);
    final settingsCtrl = ref.read(learningSettingsProvider.notifier);
    final audioSvc = ref.read(hiveAudioServiceProvider);
    final repo = ref.read(lessonRepositoryProvider);

    final trans = widget.lesson.translationFor(locale);
    final allWords = repo.getVocabulary(lessonId: widget.lesson.id, kind: 'word');
    final filteredWords = _categoryFilter == 'all'
        ? allWords
        : allWords.where((w) => w.category == _categoryFilter).toList();
    final verbs = repo.getVocabulary(lessonId: widget.lesson.id, kind: 'verb');
    final phrases =
        repo.getVocabulary(lessonId: widget.lesson.id, kind: 'phrase');

    // Group verbs by pairId into Present/Past rows
    final pairIds = <String>[];
    for (final v in verbs) {
      if (v.pairId != null && !pairIds.contains(v.pairId)) {
        pairIds.add(v.pairId!);
      }
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(trans.title),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: context.l10n.templateBasicWordsTitle),
              Tab(text: context.l10n.templateVerbsTitle),
              Tab(text: context.l10n.templatePhrasesTitle),
            ],
          ),
        ),
        body: Column(
          children: [
            // Shared toggles bar saved in Hive
            Container(
              color: Colors.white,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilterChip(
                    label: Text(
                      settings.showPronunciation
                          ? context.l10n.hidePronunciation
                          : context.l10n.showPronunciation,
                    ),
                    selected: settings.showPronunciation,
                    onSelected: (val) =>
                        settingsCtrl.setShowPronunciation(val),
                  ),
                  FilterChip(
                    label: Text(
                      settings.showTranslation
                          ? context.l10n.hideTranslation
                          : context.l10n.showTranslation,
                    ),
                    selected: settings.showTranslation,
                    onSelected: (val) => settingsCtrl.setShowTranslation(val),
                  ),
                  FilterChip(
                    label: Text(context.l10n.practiceMode),
                    selected: _practiceMode,
                    onSelected: (val) => setState(() {
                      _practiceMode = val;
                      _revealedIds.clear();
                    }),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Basic Words
                  ListView(
                    padding: const EdgeInsetsDirectional.all(16),
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: Text(context.l10n.filterAll),
                            selected: _categoryFilter == 'all',
                            onSelected: (_) =>
                                setState(() => _categoryFilter = 'all'),
                          ),
                          ChoiceChip(
                            label: Text(context.l10n.filterPronouns),
                            selected: _categoryFilter == 'pronouns',
                            onSelected: (_) =>
                                setState(() => _categoryFilter = 'pronouns'),
                          ),
                          ChoiceChip(
                            label: Text(context.l10n.filterVerbs),
                            selected: _categoryFilter == 'verbs',
                            onSelected: (_) =>
                                setState(() => _categoryFilter = 'verbs'),
                          ),
                          ChoiceChip(
                            label: Text(context.l10n.filterPrepositions),
                            selected: _categoryFilter == 'prepositions',
                            onSelected: (_) =>
                                setState(() => _categoryFilter = 'prepositions'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final item in filteredWords)
                        VocabRow(
                          item: item,
                          showPronunciation: settings.showPronunciation,
                          showTranslation: settings.showTranslation,
                          practiceHidden: _practiceMode,
                          revealed: _revealedIds.contains(item.id),
                          onReveal: () => _revealItem(item.id),
                          isAudioCached: audioSvc.hasCachedAudio(
                            lang: 'en',
                            accent: settings.accent,
                            text: item.wordEn,
                          ),
                          onSpeak: () => _speak(item),
                        ),
                    ],
                  ),

                  // Tab 2: Present & Past Verbs
                  ListView(
                    padding: const EdgeInsetsDirectional.all(16),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsetsDirectional.all(10),
                              decoration: BoxDecoration(
                                color: Colors.teal.shade700,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                context.l10n.presentColumn,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsetsDirectional.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.errorRed,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                context.l10n.pastColumn,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      for (final pairId in pairIds)
                        () {
                          final present = verbs.firstWhere(
                            (v) => v.pairId == pairId && v.tense == 'present',
                          );
                          final past = verbs.firstWhere(
                            (v) => v.pairId == pairId && v.tense == 'past',
                          );
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _VerbCard(
                                    item: present,
                                    showPronunciation:
                                        settings.showPronunciation,
                                    showTranslation: settings.showTranslation,
                                    practiceHidden: _practiceMode,
                                    revealed: _revealedIds.contains(present.id),
                                    onReveal: () => _revealItem(present.id),
                                    onSpeak: () => _speak(present),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _VerbCard(
                                    item: past,
                                    showPronunciation:
                                        settings.showPronunciation,
                                    showTranslation: settings.showTranslation,
                                    practiceHidden: _practiceMode,
                                    revealed: _revealedIds.contains(past.id),
                                    onReveal: () => _revealItem(past.id),
                                    onSpeak: () => _speak(past),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }(),
                    ],
                  ),

                  // Tab 3: Common Questions / Phrases
                  ListView(
                    padding: const EdgeInsetsDirectional.all(16),
                    children: [
                      for (final item in phrases)
                        VocabRow(
                          item: item,
                          showPronunciation: settings.showPronunciation,
                          showTranslation: settings.showTranslation,
                          practiceHidden: _practiceMode,
                          revealed: _revealedIds.contains(item.id),
                          onReveal: () => _revealItem(item.id),
                          isAudioCached: audioSvc.hasCachedAudio(
                            lang: 'en',
                            accent: settings.accent,
                            text: item.wordEn,
                          ),
                          onSpeak: () => _speak(item),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerbCard extends StatelessWidget {
  const _VerbCard({
    required this.item,
    required this.showPronunciation,
    required this.showTranslation,
    required this.practiceHidden,
    required this.revealed,
    required this.onReveal,
    required this.onSpeak,
  });

  final Vocab item;
  final bool showPronunciation;
  final bool showTranslation;
  final bool practiceHidden;
  final bool revealed;
  final VoidCallback onReveal;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final hide = practiceHidden && !revealed;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: hide ? onReveal : onSpeak,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      item.wordEn,
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up, size: 18),
                    onPressed: onSpeak,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              if (showTranslation) ...[
                const SizedBox(height: 4),
                Text(
                  hide ? context.l10n.revealMeaning : item.translationAr,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: hide
                            ? Theme.of(context).colorScheme.primary
                            : Colors.black87,
                      ),
                ),
              ],
              if (showPronunciation) ...[
                const SizedBox(height: 4),
                Text(
                  '(${item.pronunciationAr})',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade700,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
