import 'package:flutter/foundation.dart';

/// Represents a GitHub Release parsed from `/repos/{owner}/{repo}/releases/latest`.
class AppReleaseInfo {
  const AppReleaseInfo({
    required this.tagName,
    required this.version,
    required this.name,
    required this.body,
    required this.htmlUrl,
    required this.downloadUrl,
    this.publishedAt,
  });

  final String tagName;
  final String version; // Cleaned version without leading 'v', e.g. '1.1.0'
  final String name;
  final String body;
  final DateTime? publishedAt;
  final String htmlUrl;
  final String downloadUrl;

  String get changelog => body;

  /// Strips leading 'v'/'V' and surrounding whitespace from a release tag.
  static String cleanVersion(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '0.0.0';
    return trimmed.replaceFirst(RegExp(r'^[vV]+'), '');
  }

  /// Parses GitHub Releases JSON and selects the best executable asset
  /// (.apk on Android, .exe/.msix on Windows, otherwise first binary asset or htmlUrl).
  factory AppReleaseInfo.fromGitHubJson(
    Map<String, dynamic> json, {
    TargetPlatform? platformOverride,
  }) {
    final tag = (json['tag_name'] as String?) ?? '';
    final cleanedVersion = cleanVersion(tag);
    final rawName = (json['name'] as String?)?.trim();
    final releaseName =
        (rawName != null && rawName.isNotEmpty) ? rawName : 'v$cleanedVersion';
    final rawBody = (json['body'] as String?)?.trim() ?? '';
    final htmlUrl = (json['html_url'] as String?) ?? '';
    final publishedRaw = json['published_at'] as String?;
    final publishedAt =
        publishedRaw != null ? DateTime.tryParse(publishedRaw) : null;

    final assets = (json['assets'] as List?)
            ?.whereType<Map<dynamic, dynamic>>()
            .toList() ??
        const <Map<dynamic, dynamic>>[];

    final downloadUrl = _pickDownloadUrl(
      assets,
      fallbackUrl: htmlUrl,
      platform: platformOverride ?? defaultTargetPlatform,
    );

    return AppReleaseInfo(
      tagName: tag,
      version: cleanedVersion,
      name: releaseName,
      body: rawBody,
      publishedAt: publishedAt,
      htmlUrl: htmlUrl,
      downloadUrl: downloadUrl,
    );
  }

  static String _pickDownloadUrl(
    List<Map<dynamic, dynamic>> assets, {
    required String fallbackUrl,
    required TargetPlatform platform,
  }) {
    if (assets.isEmpty) return fallbackUrl;

    final preferredExts = switch (platform) {
      TargetPlatform.android => ['.apk'],
      TargetPlatform.windows => ['.exe', '.msix', '.zip'],
      TargetPlatform.macOS => ['.dmg', '.zip'],
      TargetPlatform.linux => ['.appimage', '.deb', '.tar.gz'],
      _ => ['.apk', '.exe', '.zip'],
    };

    for (final ext in preferredExts) {
      for (final asset in assets) {
        final name = ((asset['name'] as String?) ?? '').toLowerCase();
        final url = asset['browser_download_url'] as String?;
        if (name.endsWith(ext) && url != null && url.isNotEmpty) {
          return url;
        }
      }
    }

    // Fallback to any .apk / .exe / first uploaded asset if platform didn't match
    for (final asset in assets) {
      final name = ((asset['name'] as String?) ?? '').toLowerCase();
      final url = asset['browser_download_url'] as String?;
      if ((name.endsWith('.apk') || name.endsWith('.exe')) &&
          url != null &&
          url.isNotEmpty) {
        return url;
      }
    }

    final firstUrl = assets.first['browser_download_url'] as String?;
    return (firstUrl != null && firstUrl.isNotEmpty) ? firstUrl : fallbackUrl;
  }
}
