import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/data/models/app_notification.dart';

/// Fetches bilingual app notifications published in `notifications.json` on GitHub
/// and caches them in Hive so they remain visible when offline.
class NotificationService {
  NotificationService({
    required Box<dynamic> notificationsBox,
    required Box<dynamic> settingsBox,
    this.owner = 'IbrIx-ibra7im',
    this.repo = '-Siraj',
    this.branch = 'main',
    http.Client? httpClient,
  })  : _notificationsBox = notificationsBox,
        _settingsBox = settingsBox,
        _httpClient = httpClient ?? http.Client();

  final Box<dynamic> _notificationsBox;
  final Box<dynamic> _settingsBox;
  final String owner;
  final String repo;
  final String branch;
  final http.Client _httpClient;

  static const _readIdsKey = 'read_notification_ids';

  Uri get feedUri => Uri.parse(
        'https://raw.githubusercontent.com/$owner/$repo/$branch/notifications.json?t=${DateTime.now().millisecondsSinceEpoch}',
      );

  List<AppNotification> getCachedNotifications() {
    final list = _notificationsBox.values
        .whereType<Map>()
        .map((m) => AppNotification.fromMap(m))
        .where((n) => n.id.isNotEmpty)
        .toList();
    // Preserve newest first by date descending
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Set<String> getReadIds() {
    final raw = (_settingsBox.get(_readIdsKey) as List?) ?? const [];
    return raw.cast<String>().toSet();
  }

  Future<void> markAsRead(String id) async {
    final current = getReadIds()..add(id);
    await _settingsBox.put(_readIdsKey, current.toList());
  }

  Future<void> markAllAsRead() async {
    final allIds = getCachedNotifications().map((n) => n.id).toSet();
    final current = getReadIds()..addAll(allIds);
    await _settingsBox.put(_readIdsKey, current.toList());
  }

  /// Downloads the latest notifications JSON from GitHub and updates Hive cache.
  /// Returns `true` if remote refresh succeeded, `false` if offline/failed.
  Future<bool> refreshFromGitHub({required bool isOnline}) async {
    if (!isOnline) return false;
    try {
      final response = await _httpClient.get(
        feedUri,
        headers: const {
          'Cache-Control': 'no-cache',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is List) {
          await _notificationsBox.clear();
          for (final item in decoded) {
            if (item is Map) {
              final notif = AppNotification.fromMap(item);
              if (notif.id.isNotEmpty) {
                await _notificationsBox.put(notif.id, notif.toMap());
              }
            }
          }
          return true;
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
