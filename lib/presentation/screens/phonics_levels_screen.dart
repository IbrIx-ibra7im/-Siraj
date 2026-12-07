import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/phonics_models.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/lesson_alphabet_screen.dart';
import 'package:my_app/presentation/screens/phonics_blending_screen.dart';
import 'package:my_app/presentation/screens/phonics_consonants_screen.dart';
import 'package:my_app/presentation/screens/phonics_letter_sounds_screen.dart';
import 'package:my_app/presentation/screens/phonics_quiz_screen.dart';
import 'package:my_app/presentation/screens/phonics_vowels_screen.dart';
import 'package:my_app/presentation/screens/word_building_screen.dart';
import 'package:my_app/presentation/widgets/interactive_sentence.dart';
import 'package:my_app/presentation/widgets/silent_word.dart';

/// 10-Level Progressive Phonics & Reading Hub.
/// Students unlock levels sequentially (Level 1 -> Level 10), while being able
/// to replay any unlocked or completed level at any time.
class PhonicsLevelsScreen extends ConsumerStatefulWidget {
  const PhonicsLevelsScreen({super.key});

  @override
  ConsumerState<PhonicsLevelsScreen> createState() =>
      _PhonicsLevelsScreenState();
}

class _PhonicsLevelsScreenState extends ConsumerState<PhonicsLevelsScreen> {
  bool _syncing = false;

  Future<void> _syncContent() async {
    setState(() => _syncing = true);
    try {
      final isOnline = ref.read(isOnlineProvider);
      await ref
          .read(phonicsRepositoryProvider)
          .syncRemotePhonics(isOnline: isOnline);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.phonicsContentUpdated)),
      );
    } finally {
      if (mounted) {
        setState(() => _syncing = false);
      }
    }
  }

  void _openLevel(PhonicsLevel level, bool unlocked) {
    if (!unlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.levelLockedMsg)),
      );
      return;
    }

    late final Widget target;
    switch (level.kind) {
      case 'alphabet':
        target = LessonAlphabetScreen(
          phonicsLevelNumber: level.levelNumber,
          initialTab: 0,
        );
      case 'sounds':
        target = PhonicsLetterSoundsScreen(levelNumber: level.levelNumber);
      case 'vowels':
        target = PhonicsVowelsScreen(
          levelNumber: level.levelNumber,
          focusLongVowels: false,
        );
      case 'consonants':
        target = PhonicsConsonantsScreen(levelNumber: level.levelNumber);
      case 'blending':
        target = PhonicsBlendingScreen(levelNumber: level.levelNumber);
      case 'short_words':
        target = WordBuildingScreen(
          levelNumber: level.levelNumber,
          wordReadingMode: false,
        );
      case 'long_vowels':
        target = PhonicsVowelsScreen(
          levelNumber: level.levelNumber,
          focusLongVowels: true,
        );
      case 'digraphs_silent':
        target = _PhonicsDigraphsSilentLevelScreen(
          levelNumber: level.levelNumber,
        );
      case 'word_reading':
        target = WordBuildingScreen(
          levelNumber: level.levelNumber,
          wordReadingMode: true,
        );
      case 'sentence_reading':
      default:
        target = _PhonicsSentenceReadingScreen(levelNumber: level.levelNumber);
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => target),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).languageCode;
    final settings = ref.watch(learningSettingsProvider);
    final progress = ref.watch(progressProvider);
    final levels = ref.read(phonicsRepositoryProvider).getLevels();
    final completedCount = progress.completedLevels.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(context.l10n.phonicsHubTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.syncPhonicsContentBtn,
            icon: _syncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.cloud_sync_outlined),
            onPressed: _syncing ? null : _syncContent,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          // Progress & Quick Tools Header Card
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.phonicsHubSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: levels.isEmpty ? 0 : completedCount / levels.length,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 8),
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
                      ActionChip(
                        avatar: const Icon(Icons.graphic_eq, size: 18),
                        label: Text(context.l10n.letterSoundsSectionTitle),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const PhonicsLetterSoundsScreen(),
                          ),
                        ),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.grid_view, size: 18),
                        label: Text(context.l10n.blendingTitle),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const PhonicsBlendingScreen(),
                          ),
                        ),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.extension, size: 18),
                        label: Text(context.l10n.wordBuildingTitle),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const WordBuildingScreen(),
                          ),
                        ),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.quiz_outlined, size: 18),
                        label: Text(context.l10n.phonicsQuizTitle),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const PhonicsQuizScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Levels 1-10 Cards
          for (final level in levels)
            _LevelCard(
              level: level,
              locale: locale,
              unlocked: progress.isLevelUnlocked(level.levelNumber),
              completed: progress.isLevelCompleted(level.levelNumber),
              onTap: () => _openLevel(
                level,
                progress.isLevelUnlocked(level.levelNumber),
              ),
            ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.locale,
    required this.unlocked,
    required this.completed,
    required this.onTap,
  });

  final PhonicsLevel level;
  final String locale;
  final bool unlocked;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = completed
        ? AppTheme.successGreen
        : (unlocked ? AppTheme.primaryIndigo : Colors.grey);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color.withValues(alpha: 0.14),
                child: Icon(
                  completed
                      ? Icons.check_circle
                      : (unlocked ? Icons.play_arrow_rounded : Icons.lock),
                  color: color,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          context.l10n.levelLabel(level.levelNumber),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: color,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (completed)
                          Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  AppTheme.successGreen.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              context.l10n.levelCompletedBadge,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.successGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      level.titleFor(locale),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: unlocked ? null : Colors.grey.shade600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      level.subtitleFor(locale),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                '+${level.xpReward} XP',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.warningAmber,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Level 8: Silent Letters (`know`, `write`, `lamb`, `night`) & Digraphs (`SH`, `CH`, `TH`, `PH`).
class _PhonicsDigraphsSilentLevelScreen extends ConsumerWidget {
  const _PhonicsDigraphsSilentLevelScreen({required this.levelNumber});

  final int levelNumber;

  static const _silentExamples = [
    ('know', {0}, '/noʊ/', 'يعرف (K صامتة)'),
    ('write', {0}, '/raɪt/', 'يكتب (W صامتة)'),
    ('lamb', {3}, '/læm/', 'حمل / خروف صغير (B صامتة)'),
    ('night', {2, 3}, '/naɪt/', 'ليل (GH صامتة)'),
  ];

  static const _digraphExamples = [
    ('SH', 'ship', 'سفينة · /ʃ/'),
    ('CH', 'chair', 'كرسي · /tʃ/'),
    ('TH', 'three', 'ثلاثة · /θ/'),
    ('PH', 'phone', 'هاتف · /f/'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(learningSettingsProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final progress = ref.watch(progressProvider);
    final completed = progress.isLevelCompleted(levelNumber);
    final svc = ref.read(hiveAudioServiceProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(context.l10n.levelLabel(levelNumber)),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          FilledButton.tonalIcon(
            onPressed: completed
                ? null
                : () async {
                    await ref
                        .read(progressProvider.notifier)
                        .completePhonicsLevel(levelNumber, xpReward: 45);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${context.l10n.levelLabel(levelNumber)} · ${context.l10n.levelCompletedBadge}',
                        ),
                      ),
                    );
                  },
            icon: Icon(completed ? Icons.check_circle : Icons.flag_outlined),
            label: Text(
              completed
                  ? context.l10n.levelCompletedBadge
                  : context.l10n.completeLevelBtn,
            ),
          ),
          const SizedBox(height: 12),
          for (final item in _silentExamples)
            Card(
              child: ListTile(
                title: Row(
                  children: [
                    SilentWord(word: item.$1, silent: item.$2),
                    const SizedBox(width: 10),
                    Text(
                      ltr(item.$3),
                      style: const TextStyle(color: AppTheme.accentTeal),
                    ),
                  ],
                ),
                subtitle: Text(item.$4),
                trailing: IconButton(
                  icon: const Icon(Icons.volume_up),
                  onPressed: () => svc.speakEnglish(
                    item.$1,
                    british: settings.isBritish,
                    isOnline: isOnline,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          for (final d in _digraphExamples)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      AppTheme.primaryIndigo.withValues(alpha: 0.12),
                  child: Text(
                    d.$1,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryIndigo,
                    ),
                  ),
                ),
                title: Text(ltr(d.$2)),
                subtitle: Text(d.$3),
                trailing: IconButton(
                  icon: const Icon(Icons.volume_up),
                  onPressed: () => svc.speakEnglish(
                    d.$2,
                    british: settings.isBritish,
                    isOnline: isOnline,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Level 10: Sentence Reading Practice with tappable words (`InteractiveSentence`)
/// for instant offline translation + pronunciation, plus slow & normal speech.
class _PhonicsSentenceReadingScreen extends ConsumerWidget {
  const _PhonicsSentenceReadingScreen({required this.levelNumber});

  final int levelNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sentences = ref.read(phonicsRepositoryProvider).getSentences();
    final settings = ref.watch(learningSettingsProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final progress = ref.watch(progressProvider);
    final completed = progress.isLevelCompleted(levelNumber);
    final svc = ref.read(hiveAudioServiceProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(context.l10n.sentenceReadingTitle),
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
          FilledButton.tonalIcon(
            onPressed: completed
                ? null
                : () async {
                    await ref
                        .read(progressProvider.notifier)
                        .completePhonicsLevel(levelNumber, xpReward: 60);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${context.l10n.levelLabel(levelNumber)} · ${context.l10n.levelCompletedBadge}',
                        ),
                      ),
                    );
                  },
            icon: Icon(completed ? Icons.check_circle : Icons.flag_outlined),
            label: Text(
              completed
                  ? context.l10n.levelCompletedBadge
                  : context.l10n.completeLevelBtn,
            ),
          ),
          const SizedBox(height: 12),
          for (final s in sentences)
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (s.focusPattern.isNotEmpty)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Chip(label: Text(ltr(s.focusPattern))),
                      ),
                    const SizedBox(height: 8),
                    InteractiveSentence(
                      sentenceEn: s.sentenceEn,
                      textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.sentenceAr,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade700,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: () => svc.speakEnglish(
                            s.sentenceEn,
                            british: settings.isBritish,
                            isOnline: isOnline,
                          ),
                          icon: const Icon(Icons.volume_up, size: 18),
                          label: Text(context.l10n.pronounceBtn),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () => svc.speakEnglish(
                            s.sentenceEn,
                            british: settings.isBritish,
                            isOnline: isOnline,
                            slow: true,
                          ),
                          icon: const Icon(Icons.slow_motion_video, size: 18),
                          label: Text(context.l10n.slowAudioLabel),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
