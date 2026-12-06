import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/data/models/question_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
  });

  final String lessonId;
  final String lessonTitle;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int _index = 0;
  int? _selectedOption;
  int _score = 0;
  bool _finished = false;

  late final List<QuizQuestion> _questions;

  @override
  void initState() {
    super.initState();
    _questions = ref
        .read(lessonRepositoryProvider)
        .getQuestionsForLesson(widget.lessonId);
  }

  void _selectAnswer(int optionIndex, QuizQuestion question) {
    if (_selectedOption != null) return;
    setState(() {
      _selectedOption = optionIndex;
      if (optionIndex == question.correctIndex) {
        _score++;
      }
    });
  }

  Future<void> _next() async {
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _selectedOption = null;
      });
    } else {
      await ref.read(progressProvider.notifier).recordQuizCompletion(
            lessonId: widget.lessonId,
            score: _score,
            total: _questions.length,
          );
      setState(() => _finished = true);
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _selectedOption = null;
      _score = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).languageCode;
    final settings = ref.watch(learningSettingsProvider);
    final isOnline = ref.watch(isOnlineProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('${context.l10n.quizTitle} · ${widget.lessonTitle}'),
      ),
      body: _questions.isEmpty
          ? Center(child: Text(context.l10n.noTranslationFound))
          : _finished
              ? Center(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(24),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.emoji_events,
                              size: 64,
                              color: AppTheme.primaryIndigo,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              context.l10n.quizScoreTitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              context.l10n
                                  .quizScoreResult(_score, _questions.length),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                OutlinedButton(
                                  onPressed: _restart,
                                  child: Text(context.l10n.playAgain),
                                ),
                                const SizedBox(width: 12),
                                FilledButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: Text(context.l10n.done),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : () {
                  final question = _questions[_index];
                  final trans = question.translationFor(locale);
                  final isAnswered = _selectedOption != null;
                  final isCorrect = _selectedOption == question.correctIndex;

                  return ListView(
                    padding: const EdgeInsetsDirectional.all(16),
                    children: [
                      LinearProgressIndicator(
                        value: (_index + 1) / _questions.length,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.l10n
                            .questionProgress(_index + 1, _questions.length),
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trans.prompt,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              if (question.audioWord != null) ...[
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final svc =
                                        ref.read(hiveAudioServiceProvider);
                                    await svc.speakEnglish(
                                      question.audioWord!,
                                      british: settings.isBritish,
                                      isOnline: isOnline,
                                    );
                                    ref
                                        .read(audioCacheStatsProvider.notifier)
                                        .state = svc.getStats();
                                  },
                                  icon: const Icon(Icons.volume_up),
                                  label: Text(context.l10n.listenBtn),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < trans.options.length; i++)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(bottom: 8),
                          child: _QuizOptionButton(
                            label: trans.options[i],
                            isAnswered: isAnswered,
                            isSelected: _selectedOption == i,
                            isCorrectOption: i == question.correctIndex,
                            onTap: () => _selectAnswer(i, question),
                          ),
                        ),
                      if (isAnswered) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsetsDirectional.all(14),
                          decoration: BoxDecoration(
                            color: isCorrect
                                ? Colors.green.shade50
                                : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isCorrect
                                  ? Colors.green.shade300
                                  : Colors.red.shade300,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isCorrect
                                    ? context.l10n.correctAnswer
                                    : context.l10n.wrongAnswer,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: isCorrect
                                          ? AppTheme.successGreen
                                          : AppTheme.errorRed,
                                    ),
                              ),
                              if (trans.explanation != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  '${context.l10n.explanationLabel}: ${trans.explanation!}',
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _next,
                          child: Text(
                            _index + 1 < _questions.length
                                ? context.l10n.nextQuestion
                                : context.l10n.finishQuiz,
                          ),
                        ),
                      ],
                    ],
                  );
                }(),
    );
  }
}

class _QuizOptionButton extends StatelessWidget {
  const _QuizOptionButton({
    required this.label,
    required this.isAnswered,
    required this.isSelected,
    required this.isCorrectOption,
    required this.onTap,
  });

  final String label;
  final bool isAnswered;
  final bool isSelected;
  final bool isCorrectOption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bgColor = Colors.white;
    Color borderColor = AppTheme.cardBorder;

    if (isAnswered) {
      if (isCorrectOption) {
        bgColor = Colors.green.shade50;
        borderColor = AppTheme.successGreen;
      } else if (isSelected) {
        bgColor = Colors.red.shade50;
        borderColor = AppTheme.errorRed;
      }
    }

    return InkWell(
      onTap: isAnswered ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsetsDirectional.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (isAnswered && isCorrectOption)
              const Icon(Icons.check_circle, color: AppTheme.successGreen)
            else if (isAnswered && isSelected && !isCorrectOption)
              const Icon(Icons.cancel, color: AppTheme.errorRed),
          ],
        ),
      ),
    );
  }
}
