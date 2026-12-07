import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:url_launcher/url_launcher.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconForType(String type) {
    return switch (type) {
      'update' => Icons.system_update,
      'video' => Icons.play_circle_fill,
      'lesson' => Icons.menu_book,
      'warning' => Icons.warning_amber_rounded,
      _ => Icons.notifications_active,
    };
  }

  Color _colorForType(String type) {
    return switch (type) {
      'update' => AppTheme.primaryIndigo,
      'video' => Colors.red.shade600,
      'lesson' => AppTheme.accentTeal,
      'warning' => AppTheme.warningAmber,
      _ => AppTheme.primaryIndigo,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).languageCode;
    final state = ref.watch(notificationsProvider);
    final ctrl = ref.read(notificationsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(context.l10n.notificationsTitle),
        actions: [
          if (state.unreadCount > 0)
            IconButton(
              icon: const Icon(Icons.done_all),
              tooltip: context.l10n.markAllReadBtn,
              onPressed: () => ctrl.markAllAsRead(),
            ),
          IconButton(
            icon: state.loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.refresh),
            tooltip: context.l10n.refreshNotificationsBtn,
            onPressed: state.loading
                ? null
                : () async {
                    final ok = await ctrl.refresh();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? context.l10n.notificationsUpdated
                                : context.l10n.errorNetwork,
                          ),
                        ),
                      );
                    }
                  },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 4),
            child: Row(
              children: [
                const Icon(Icons.cloud_sync, size: 16, color: AppTheme.accentTeal),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.l10n.notificationsSyncSource,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: state.items.isEmpty
                ? Center(child: Text(context.l10n.noNotificationsYet))
                : RefreshIndicator(
                    onRefresh: () => ctrl.refresh(),
                    child: ListView.builder(
                      padding: const EdgeInsetsDirectional.all(16),
                      itemCount: state.items.length,
                      itemBuilder: (context, index) {
                        final item = state.items[index];
                        final isUnread = !state.readIds.contains(item.id);
                        final accentColor = _colorForType(item.type);
                        final dateStr = item.parsedDate != null
                            ? formatDate(item.parsedDate!, locale)
                            : item.date;

                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isUnread
                                  ? AppTheme.primaryIndigo
                                  : AppTheme.cardBorder,
                              width: isUnread ? 1.5 : 1,
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => ctrl.markAsRead(item.id),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor:
                                            accentColor.withValues(alpha: 0.12),
                                        child: Icon(
                                          _iconForType(item.type),
                                          color: accentColor,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.titleFor(locale),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            if (dateStr.isNotEmpty)
                                              Text(
                                                dateStr,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color:
                                                          Colors.grey.shade600,
                                                    ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      if (isUnread)
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: const BoxDecoration(
                                            color: AppTheme.primaryIndigo,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    item.bodyFor(locale),
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  if (item.actionUrl.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Align(
                                      alignment: AlignmentDirectional.centerEnd,
                                      child: OutlinedButton.icon(
                                        onPressed: () async {
                                          await ctrl.markAsRead(item.id);
                                          final uri =
                                              Uri.tryParse(item.actionUrl);
                                          if (uri != null) {
                                            await launchUrl(
                                              uri,
                                              mode: LaunchMode
                                                  .externalApplication,
                                            );
                                          }
                                        },
                                        icon: const Icon(
                                          Icons.open_in_new,
                                          size: 16,
                                        ),
                                        label: Text(context.l10n.openLinkBtn),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
