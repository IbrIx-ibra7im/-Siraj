import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/alphabet_letter_model.dart';
import 'package:my_app/data/models/lesson_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/quiz_screen.dart';

/// Lesson 1 & Phonics Levels 1–2: English Alphabet & Letter Sounds (A–Z).
/// Preserves the 5 classic tabs while enriching Letters with complete Phonics
/// cards (letter name, phoneme sound, Arabic approximation, slow/repeat audio,
/// and illustrated example word).
class LessonAlphabetScreen extends ConsumerStatefulWidget {
  const LessonAlphabetScreen({
    super.key,
    this.lesson,
    this.phonicsLevelNumber,
    this.initialTab = 0,
  });

  final LessonModel? lesson;
  final int? phonicsLevelNumber;
  final int initialTab;

  @override
  ConsumerState<LessonAlphabetScreen> createState() =>
      _LessonAlphabetScreenState();
}

class _LessonAlphabetScreenState extends ConsumerState<LessonAlphabetScreen> {
  Future<void> _speakText(
    String text, {
    required bool british,
    bool? slow,
  }) async {
    final svc = ref.read(hiveAudioServiceProvider);
    final isOnline = ref.read(isOnlineProvider);
    await svc.speakEnglish(
      text,
      british: british,
      isOnline: isOnline,
      slow: slow,
    );
    ref.read(audioCacheStatsProvider.notifier).state = svc.getStats();
  }

  Future<void> _repeatSound(String text, {required bool british}) async {
    await _speakText(text, british: british);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    await _speakText(text, british: british);
  }

  Future<void> _markLevelDone() async {
    final levelNum = widget.phonicsLevelNumber;
    if (levelNum == null) return;
    await ref
        .read(progressProvider.notifier)
        .completePhonicsLevel(levelNum, xpReward: 30);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${context.l10n.levelLabel(levelNum)} · ${context.l10n.levelCompletedBadge}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).languageCode;
    final settings = ref.watch(learningSettingsProvider);
    final progress = ref.watch(progressProvider);
    final trans = widget.lesson?.translationFor(locale);
    final title = trans?.title ??
        (widget.phonicsLevelNumber == 2
            ? '${context.l10n.levelLabel(2)} · ${context.l10n.letterSoundLabel}'
            : '${context.l10n.levelLabel(1)} · ${context.l10n.tabLetters}');
    final letters = ref.read(lessonRepositoryProvider).getAlphabetLetters();
    final levelCompleted = widget.phonicsLevelNumber != null &&
        progress.isLevelCompleted(widget.phonicsLevelNumber!);

    return DefaultTabController(
      length: 5,
      initialIndex: widget.initialTab.clamp(0, 4),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(title),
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
              onSpeak: _speakText,
            ),
            _AllLettersPhonicsTab(
              letters: letters,
              accent: settings.accent,
              slowAudio: settings.slowAudioMode,
              onToggleSlow: (v) => ref
                  .read(learningSettingsProvider.notifier)
                  .setSlowAudioMode(v),
              onSpeak: _speakText,
              onRepeat: _repeatSound,
              phonicsLevelNumber: widget.phonicsLevelNumber,
              levelCompleted: levelCompleted,
              onCompleteLevel: _markLevelDone,
            ),
            _BPComparisonTab(onSpeak: _speakText),
            const _CapitalRulesTab(),
            _AlphabetReviewTab(
              lessonId: widget.lesson?.id ?? 'lesson_alphabet',
              lessonTitle: title,
              phonicsLevelNumber: widget.phonicsLevelNumber,
              levelCompleted: levelCompleted,
              onCompleteLevel: _markLevelDone,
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
  final Future<void> Function(String, {required bool british, bool? slow})
      onSpeak;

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

class _AllLettersPhonicsTab extends StatefulWidget {
  const _AllLettersPhonicsTab({
    required this.letters,
    required this.accent,
    required this.slowAudio,
    required this.onToggleSlow,
    required this.onSpeak,
    required this.onRepeat,
    required this.phonicsLevelNumber,
    required this.levelCompleted,
    required this.onCompleteLevel,
  });

  final List<AlphabetLetter> letters;
  final String accent;
  final bool slowAudio;
  final ValueChanged<bool> onToggleSlow;
  final Future<void> Function(String, {required bool british, bool? slow})
      onSpeak;
  final Future<void> Function(String, {required bool british}) onRepeat;
  final int? phonicsLevelNumber;
  final bool levelCompleted;
  final Future<void> Function() onCompleteLevel;

  @override
  State<_AllLettersPhonicsTab> createState() => _AllLettersPhonicsTabState();
}

class _AllLettersPhonicsTabState extends State<_AllLettersPhonicsTab> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final active = widget.letters[_selectedIndex];
    final isUk = widget.accent == 'uk';
    final soundSpeak =
        active.soundSpeakText.isNotEmpty ? active.soundSpeakText : active.upper;

    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        // Slow mode + letter selector strip
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilterChip(
              avatar: Icon(
                widget.slowAudio ? Icons.speed : Icons.play_arrow,
                size: 18,
              ),
              label: Text(
                widget.slowAudio
                    ? context.l10n.slowAudioLabel
                    : context.l10n.normalAudioLabel,
              ),
              selected: widget.slowAudio,
              onSelected: widget.onToggleSlow,
            ),
            if (widget.phonicsLevelNumber != null)
              FilledButton.tonalIcon(
                onPressed: widget.levelCompleted ? null : widget.onCompleteLevel,
                icon: Icon(
                  widget.levelCompleted
                      ? Icons.check_circle
                      : Icons.flag_outlined,
                  size: 18,
                ),
                label: Text(
                  widget.levelCompleted
                      ? context.l10n.levelCompletedBadge
                      : context.l10n.completeLevelBtn,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Spotlight Interactive Phonics Card
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppTheme.primaryIndigo,
                            AppTheme.primaryDark,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${active.upper} ${active.lower}',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${context.l10n.letterNameLabel}: ${active.displayArabicName(widget.accent)} ${ltr(active.phonetic)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          if (active.letterSound.isNotEmpty)
                            Text(
                              '${context.l10n.letterSoundLabel}: ${ltr(active.letterSound)}',
                              style: const TextStyle(
                                color: AppTheme.accentTeal,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          if (active.soundApproxAr.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              '${context.l10n.arabicApproxLabel}: ${active.soundApproxAr}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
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
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
                if (active.exampleWord.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsetsDirectional.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.accentTeal.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.accentTeal.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (active.exampleEmoji.isNotEmpty) ...[
                          Text(
                            active.exampleEmoji,
                            style: const TextStyle(fontSize: 34),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.exampleWordLabel,
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              Text(
                                '${active.upper} ${active.lower} — ${ltr(active.exampleWord)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              if (active.exampleMeaningAr.isNotEmpty)
                                Text(
                                  active.exampleMeaningAr,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                        IconButton.filledTonal(
                          onPressed: () => widget.onSpeak(
                            active.exampleWord,
                            british: isUk,
                          ),
                          icon: const Icon(Icons.volume_up),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () =>
                          widget.onSpeak(active.upper, british: isUk),
                      icon: const Icon(Icons.record_voice_over, size: 18),
                      label: Text(context.l10n.letterNameLabel),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          widget.onSpeak(soundSpeak, british: isUk),
                      icon: const Icon(Icons.graphic_eq, size: 18),
                      label: Text(context.l10n.letterSoundLabel),
                    ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          widget.onRepeat(soundSpeak, british: isUk),
                      icon: const Icon(Icons.replay, size: 18),
                      label: Text(context.l10n.repeatListenBtn),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Quick 26-letter interactive selector chips
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < widget.letters.length; i++)
              ChoiceChip(
                label: Text(
                  '${widget.letters[i].upper}${widget.letters[i].lower}',
                  textDirection: TextDirection.ltr,
                ),
                selected: _selectedIndex == i,
                onSelected: (_) {
                  setState(() => _selectedIndex = i);
                  final item = widget.letters[i];
                  widget.onSpeak(
                    item.soundSpeakText.isNotEmpty
                        ? item.soundSpeakText
                        : item.upper,
                    british: isUk,
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Full 26-letter reference cards with US/UK & word audio
        for (var i = 0; i < widget.letters.length; i++)
          _LetterListCard(
            item: widget.letters[i],
            accent: widget.accent,
            selected: i == _selectedIndex,
            onSelect: () => setState(() => _selectedIndex = i),
            onSpeakUs: () =>
                widget.onSpeak(widget.letters[i].upper, british: false),
            onSpeakUk: () =>
                widget.onSpeak(widget.letters[i].upper, british: true),
            onSpeakWord: widget.letters[i].exampleWord.isNotEmpty
                ? () => widget.onSpeak(
                      widget.letters[i].exampleWord,
                      british: isUk,
                    )
                : null,
          ),
      ],
    );
  }
}

class _LetterListCard extends StatelessWidget {
  const _LetterListCard({
    required this.item,
    required this.accent,
    required this.selected,
    required this.onSelect,
    required this.onSpeakUs,
    required this.onSpeakUk,
    this.onSpeakWord,
  });

  final AlphabetLetter item;
  final String accent;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback onSpeakUs;
  final VoidCallback onSpeakUk;
  final VoidCallback? onSpeakWord;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? AppTheme.primaryIndigo : AppTheme.cardBorder,
          width: selected ? 1.8 : 1,
        ),
      ),
      child: ListTile(
        onTap: onSelect,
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
          '(${item.displayArabicName(accent)})  ${ltr(item.phonetic)}'
          '${item.exampleWord.isNotEmpty ? ' · ${item.exampleEmoji} ${ltr(item.exampleWord)}' : ''}',
        ),
        subtitle: item.soundApproxAr.isNotEmpty
            ? Text('${item.letterSound} · ${item.soundApproxAr}')
            : null,
        trailing: Wrap(
          spacing: 2,
          children: [
            TextButton(
              onPressed: onSpeakUs,
              child: Text(context.l10n.usAccentBtn),
            ),
            TextButton(
              onPressed: onSpeakUk,
              child: Text(context.l10n.ukAccentBtn),
            ),
            if (onSpeakWord != null)
              IconButton(
                icon: const Icon(Icons.volume_up_outlined, size: 20),
                onPressed: onSpeakWord,
              ),
          ],
        ),
      ),
    );
  }
}

class _BPComparisonTab extends StatelessWidget {
  const _BPComparisonTab({required this.onSpeak});

  final Future<void> Function(String, {required bool british, bool? slow})
      onSpeak;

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
                  leading: const Icon(
                    Icons.looks_one,
                    color: AppTheme.primaryIndigo,
                  ),
                  title: Text(context.l10n.capitalRuleStart),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.looks_two,
                    color: AppTheme.primaryIndigo,
                  ),
                  title: Text(context.l10n.capitalRuleProper),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.looks_3,
                    color: AppTheme.primaryIndigo,
                  ),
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
    required this.lessonId,
    required this.lessonTitle,
    required this.phonicsLevelNumber,
    required this.levelCompleted,
    required this.onCompleteLevel,
  });

  final String lessonId;
  final String lessonTitle;
  final int? phonicsLevelNumber;
  final bool levelCompleted;
  final Future<void> Function() onCompleteLevel;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.compare_arrows,
              color: AppTheme.primaryIndigo,
            ),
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
                  lessonId: lessonId,
                  lessonTitle: lessonTitle,
                ),
              ),
            );
          },
          child: Text(context.l10n.startExercise),
        ),
        if (phonicsLevelNumber != null) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: levelCompleted ? null : onCompleteLevel,
            icon: Icon(
              levelCompleted ? Icons.check_circle : Icons.flag,
            ),
            label: Text(
              levelCompleted
                  ? context.l10n.levelCompletedBadge
                  : context.l10n.completeLevelBtn,
            ),
          ),
        ],
      ],
    );
  }
}
