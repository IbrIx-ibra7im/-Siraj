import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/alphabet_letter_model.dart';
import 'package:my_app/data/models/lesson_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/quiz_screen.dart';

/// Lesson 1: English Alphabet (Pages 6–7):
/// 5 tabs:
/// 1) Shapes (شكلان)
/// 2) Letters A-Z (الحروف) with Arabic names + Zz US/UK difference
/// 3) B - P comparison
/// 4) Capital letter rules
/// 5) Review exercises
class LessonAlphabetScreen extends ConsumerStatefulWidget {
  const LessonAlphabetScreen({super.key, required this.lesson});

  final LessonModel lesson;

  @override
  ConsumerState<LessonAlphabetScreen> createState() =>
      _LessonAlphabetScreenState();
}

class _LessonAlphabetScreenState extends ConsumerState<LessonAlphabetScreen> {
  Future<void> _speakLetter(String letter, {required bool british}) async {
    final svc = ref.read(hiveAudioServiceProvider);
    final isOnline = ref.read(isOnlineProvider);
    await svc.speakEnglish(letter, british: british, isOnline: isOnline);
    ref.read(audioCacheStatsProvider.notifier).state = svc.getStats();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).languageCode;
    final settings = ref.watch(learningSettingsProvider);
    final trans = widget.lesson.translationFor(locale);
    final letters = ref.read(lessonRepositoryProvider).getAlphabetLetters();

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(trans.title),
          bottom: TabBar(
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: context.l10n.tabTwoShapes),
              Tab(text: context.l10n.tabLetters),
              Tab(text: context.l10n.tabBP),
              Tab(text: context.l10n.tabCapital),
              Tab(text: context.l10n.tabReview),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _TwoShapesTab(
              letters: letters,
              accent: settings.accent,
              onSpeak: _speakLetter,
            ),
            _AllLettersTab(
              letters: letters,
              accent: settings.accent,
              onSpeak: _speakLetter,
            ),
            _BPComparisonTab(onSpeak: _speakLetter),
            const _CapitalRulesTab(),
            _AlphabetReviewTab(
              lesson: widget.lesson,
              lessonTitle: trans.title,
            ),
          ],
        ),
      ),
    );
  }
}

class _TwoShapesTab extends StatelessWidget {
  const _TwoShapesTab({
    required this.letters,
    required this.accent,
    required this.onSpeak,
  });

  final List<AlphabetLetter> letters;
  final String accent;
  final Future<void> Function(String, {required bool british}) onSpeak;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              children: [
                Text(
                  context.l10n.everyLetterTwoShapes,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Aa   Bb   Cc',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryIndigo,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.alphabetNoteZ,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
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
            return Card(
              margin: EdgeInsets.zero,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onSpeak(item.upper, british: accent == 'uk'),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${item.upper}${item.lower}',
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppTheme.primaryDark,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '( ${item.displayArabicName(accent)} )',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton.tonalIcon(
              onPressed: () => onSpeak('A B C Z', british: false),
              icon: const Icon(Icons.volume_up, size: 18),
              label: Text(context.l10n.usAccentBtn),
            ),
            const SizedBox(width: 10),
            FilledButton.tonalIcon(
              onPressed: () => onSpeak('A B C Z', british: true),
              icon: const Icon(Icons.volume_up, size: 18),
              label: Text(context.l10n.ukAccentBtn),
            ),
          ],
        ),
      ],
    );
  }
}

class _AllLettersTab extends StatelessWidget {
  const _AllLettersTab({
    required this.letters,
    required this.accent,
    required this.onSpeak,
  });

  final List<AlphabetLetter> letters;
  final String accent;
  final Future<void> Function(String, {required bool british}) onSpeak;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsetsDirectional.all(16),
      itemCount: letters.length,
      itemBuilder: (context, index) {
        final item = letters[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.primaryIndigo.withValues(alpha: 0.1),
              child: Text(
                '${item.upper}${item.lower}',
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  color: AppTheme.primaryIndigo,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              '(${item.displayArabicName(accent)})  ${ltr(item.phonetic)}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () => onSpeak(item.upper, british: false),
                  child: Text(context.l10n.usAccentBtn),
                ),
                TextButton(
                  onPressed: () => onSpeak(item.upper, british: true),
                  child: Text(context.l10n.ukAccentBtn),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BPComparisonTab extends StatelessWidget {
  const _BPComparisonTab({required this.onSpeak});

  final Future<void> Function(String, {required bool british}) onSpeak;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.bpComparisonTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(context.l10n.bpComparisonDesc),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsetsDirectional.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(context.l10n.bpAirTestHint),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _SoundPairCard(
                letter: 'Pp',
                words: const ['pen', 'park'],
                onSpeak: (w) => onSpeak(w, british: false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SoundPairCard(
                letter: 'Bb',
                words: const ['book', 'ball'],
                onSpeak: (w) => onSpeak(w, british: false),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SoundPairCard extends StatelessWidget {
  const _SoundPairCard({
    required this.letter,
    required this.words,
    required this.onSpeak,
  });

  final String letter;
  final List<String> words;
  final void Function(String) onSpeak;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          children: [
            Text(
              letter,
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryIndigo,
                  ),
            ),
            const Divider(),
            for (final w in words)
              ListTile(
                dense: true,
                contentPadding: EdgeInsetsDirectional.zero,
                title: Text(w, textDirection: TextDirection.ltr),
                trailing: IconButton(
                  icon: const Icon(Icons.volume_up),
                  onPressed: () => onSpeak(w),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CapitalRulesTab extends StatelessWidget {
  const _CapitalRulesTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.capitalRulesTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.looks_one, color: AppTheme.primaryIndigo),
                  title: Text(context.l10n.capitalRuleStart),
                ),
                ListTile(
                  leading: const Icon(Icons.looks_two, color: AppTheme.primaryIndigo),
                  title: Text(context.l10n.capitalRuleProper),
                ),
                ListTile(
                  leading: const Icon(Icons.looks_3, color: AppTheme.primaryIndigo),
                  title: Text(context.l10n.capitalRulePronounI),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AlphabetReviewTab extends StatelessWidget {
  const _AlphabetReviewTab({
    required this.lesson,
    required this.lessonTitle,
  });

  final LessonModel lesson;
  final String lessonTitle;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.compare_arrows, color: AppTheme.primaryIndigo),
            title: Text(context.l10n.matchUpperLower),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.quiz, color: AppTheme.primaryIndigo),
            title: Text(context.l10n.chooseArabicName),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.hearing, color: AppTheme.primaryIndigo),
            title: Text(context.l10n.listenAndChoose),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => QuizScreen(
                  lessonId: lesson.id,
                  lessonTitle: lessonTitle,
                ),
              ),
            );
          },
          child: Text(context.l10n.startExercise),
        ),
      ],
    );
  }
}
