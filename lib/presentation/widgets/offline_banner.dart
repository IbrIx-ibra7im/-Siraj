import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';

class OfflineStatusChip extends ConsumerWidget {
  const OfflineStatusChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isOnlineProvider);
    final stats = ref.watch(audioCacheStatsProvider);

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isOnline ? Colors.teal.shade50 : Colors.amber.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isOnline ? Colors.teal.shade200 : Colors.amber.shade300,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOnline ? Icons.cloud_done : Icons.offline_bolt,
            size: 16,
            color: isOnline ? Colors.teal.shade700 : Colors.amber.shade900,
          ),
          const SizedBox(width: 6),
          Text(
            isOnline ? context.l10n.onlineMode : context.l10n.offlineMode,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: isOnline ? Colors.teal.shade900 : Colors.amber.shade900,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(width: 8),
          Text(
            '· ${formatNumber(stats.fileCount, ref.watch(localeProvider).languageCode)}',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
