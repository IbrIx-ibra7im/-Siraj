import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/repositories/dictionary_repository.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';

/// Renders an English sentence where every word is tappable via `TapGestureRecognizer`
/// inside `TextSpan` (Section 5, Page 12). Tapping any word runs the 4-step
/// dictionary lookup pipeline and opens a popup with Arabic translation & audio.
class InteractiveSentence extends ConsumerStatefulWidget {
  const InteractiveSentence({
    super.key,
    required this.sentenceEn,
    this.highlightWord,
    this.textStyle,
  });

  final String sentenceEn;
  final String? highlightWord;
  final TextStyle? textStyle;

  @override
  ConsumerState<InteractiveSentence> createState() =>
      _InteractiveSentenceState();
}

class _InteractiveSentenceState extends ConsumerState<InteractiveSentence> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  void _clearRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  Future<void> _onWordTapped(String rawToken) async {
    final dictRepo = ref.read(dictionaryRepositoryProvider);
    final isOnline = ref.read(isOnlineProvider);
    final result = await dictRepo.lookupWord(rawToken, isOnline: isOnline);
    if (!mounted) return;

    final audioService = ref.read(hiveAudioServiceProvider);
    final settings = ref.read(learningSettingsProvider);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final vocab = result.vocab;
        return AlertDialog(
          title: Row(
            children: [
              Expanded(
                child: Text(
                  vocab?.wordEn ?? result.normalizedWord,
                  textDirection: TextDirection.ltr,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.volume_up),
                tooltip: dialogContext.l10n.listenBtn,
                onPressed: () async {
                  await audioService.speakEnglish(
                    vocab?.wordEn ?? result.normalizedWord,
                    british: settings.isBritish,
                    isOnline: isOnline,
                  );
                  ref.read(audioCacheStatsProvider.notifier).state =
                      audioService.getStats();
                },
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (vocab != null) ...[
                if (vocab.phonetic.isNotEmpty)
                  Text(
                    vocab.phonetic,
                    textDirection: TextDirection.ltr,
                    style: Theme.of(dialogContext).textTheme.bodySmall,
                  ),
                const SizedBox(height: 8),
                Text(
                  vocab.translationAr,
                  style: Theme.of(dialogContext)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (vocab.pronunciationAr.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(vocab.pronunciationAr),
                ],
                const SizedBox(height: 12),
                Chip(
                  avatar: const Icon(Icons.storage, size: 16),
                  label: Text(
                    result.source == LookupSource.hiveCache
                        ? dialogContext.l10n.lookupStepHive
                        : dialogContext.l10n.lookupStepSupabase,
                  ),
                ),
              ] else ...[
                Text(dialogContext.l10n.noTranslationFound),
                const SizedBox(height: 8),
                Text(
                  dialogContext.l10n
                      .lookupStepNormalized(ltr(result.normalizedWord)),
                  style: Theme.of(dialogContext).textTheme.bodySmall,
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(dialogContext.l10n.close),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    _clearRecognizers();
    final tokens = widget.sentenceEn.split(' ');
    final baseStyle = widget.textStyle ??
        Theme.of(context).textTheme.titleMedium?.copyWith(
              height: 1.5,
            );

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text.rich(
        TextSpan(
          children: [
            for (var i = 0; i < tokens.length; i++) ...[
              () {
                final token = tokens[i];
                final clean = normalizeLookupWord(token);
                final isHighlighted = widget.highlightWord != null &&
                    clean == normalizeLookupWord(widget.highlightWord!);
                final recognizer = TapGestureRecognizer()
                  ..onTap = () => _onWordTapped(token);
                _recognizers.add(recognizer);

                return TextSpan(
                  text: token,
                  recognizer: recognizer,
                  style: baseStyle?.copyWith(
                    color: isHighlighted
                        ? Theme.of(context).colorScheme.primary
                        : baseStyle.color,
                    fontWeight:
                        isHighlighted ? FontWeight.bold : FontWeight.w500,
                    decoration: TextDecoration.underline,
                    decorationStyle: TextDecorationStyle.dotted,
                  ),
                );
              }(),
              if (i < tokens.length - 1) const TextSpan(text: ' '),
            ],
          ],
        ),
        textDirection: TextDirection.ltr,
      ),
    );
  }
}
