import 'package:flutter/material.dart';
import 'package:my_app/data/models/vocab_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';

/// Matches the `VocabRow` specification from Section 4.2 (Pages 8–9)
/// using directional padding/alignment and LTR isolation for English text.
class VocabRow extends StatelessWidget {
  const VocabRow({
    super.key,
    required this.item,
    required this.showPronunciation,
    required this.showTranslation,
    required this.onSpeak,
    this.practiceHidden = false,
    this.revealed = false,
    this.onReveal,
    this.isAudioCached = false,
    this.onEdit,
    this.onDelete,
  });

  final Vocab item;
  final bool showPronunciation;
  final bool showTranslation;
  final VoidCallback onSpeak;
  final bool practiceHidden;
  final bool revealed;
  final VoidCallback? onReveal;
  final bool isAudioCached;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final hideMeaning = practiceHidden && !revealed;

    return Card(
      child: ListTile(
        contentPadding:
            const EdgeInsetsDirectional.only(start: 16, end: 8, top: 4, bottom: 4),
        onTap: hideMeaning ? onReveal : null,
        title: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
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
              if (item.phonetic.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  item.phonetic,
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
              ],
            ],
          ),
        ),
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showPronunciation && item.pronunciationAr.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 4),
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.pronunciationAr,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.brown.shade800,
                        ),
                  ),
                ),
              ),
            if (showTranslation)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 4),
                child: hideMeaning
                    ? Text(
                        context.l10n.revealMeaning,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontStyle: FontStyle.italic,
                            ),
                      )
                    : Text(
                        item.translationAr,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                      ),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isAudioCached)
              Tooltip(
                message: context.l10n.audioSavedInHive,
                child: Icon(
                  Icons.offline_pin,
                  size: 16,
                  color: Colors.teal.shade600,
                ),
              ),
            IconButton(
              icon: const Icon(Icons.volume_up),
              tooltip: context.l10n.listenBtn,
              onPressed: onSpeak,
            ),
            if (onEdit != null)
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                tooltip: context.l10n.editBtn,
                onPressed: onEdit,
              ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                tooltip: context.l10n.deleteBtn,
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}
