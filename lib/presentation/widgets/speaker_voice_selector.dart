import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/data/models/speaker_voice.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';

/// Allows choosing between Female ("بنت") and Male ("ولد") speaker voices
/// and previewing the selected voice immediately.
class SpeakerVoiceSelector extends ConsumerWidget {
  const SpeakerVoiceSelector({super.key});

  String _voiceLabel(BuildContext context, SpeakerVoice voice) {
    return switch (voice.id) {
      'female_calm' => context.l10n.voiceFemaleCalm,
      'female_clear' => context.l10n.voiceFemaleClear,
      'male_deep' => context.l10n.voiceMaleDeep,
      'male_clear' => context.l10n.voiceMaleClear,
      _ => context.l10n.voiceFemaleCalm,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(learningSettingsProvider);
    final ctrl = ref.read(learningSettingsProvider.notifier);
    final activeVoice = settings.speakerVoice;

    Future<void> previewVoice(SpeakerVoice voice) async {
      final svc = ref.read(hiveAudioServiceProvider);
      final isOnline = ref.read(isOnlineProvider);
      await svc.speakEnglish(
        context.l10n.voicePreviewSample,
        british: settings.isBritish,
        isOnline: isOnline,
        voice: voice,
      );
      ref.read(audioCacheStatsProvider.notifier).state = svc.getStats();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.speakerVoiceTitle,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _GenderCard(
                label: context.l10n.femaleSpeakerLabel,
                icon: Icons.face_3,
                selected: activeVoice.isFemale,
                onTap: () async {
                  final target = activeVoice.isFemale
                      ? activeVoice
                      : SpeakerVoice.femaleCalm;
                  ctrl.setSpeakerVoice(target.id);
                  await previewVoice(target);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _GenderCard(
                label: context.l10n.maleSpeakerLabel,
                icon: Icons.face,
                selected: !activeVoice.isFemale,
                onTap: () async {
                  final target = !activeVoice.isFemale
                      ? activeVoice
                      : SpeakerVoice.maleDeep;
                  ctrl.setSpeakerVoice(target.id);
                  await previewVoice(target);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final voice in SpeakerVoice.all)
              ChoiceChip(
                avatar: Icon(
                  voice.isFemale ? Icons.face_3 : Icons.face,
                  size: 16,
                ),
                label: Text(_voiceLabel(context, voice)),
                selected: activeVoice.id == voice.id,
                onSelected: (_) async {
                  ctrl.setSpeakerVoice(voice.id);
                  await previewVoice(voice);
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: () => previewVoice(activeVoice),
            icon: const Icon(Icons.play_arrow, size: 18),
            label: Text(context.l10n.previewVoiceBtn),
          ),
        ),
      ],
    );
  }
}

class _GenderCard extends StatelessWidget {
  const _GenderCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.primaryIndigo.withValues(alpha: 0.1)
              : AppTheme.surfaceBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.primaryIndigo : AppTheme.cardBorder,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? AppTheme.primaryIndigo : Colors.grey.shade700,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: selected ? AppTheme.primaryIndigo : Colors.black87,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
