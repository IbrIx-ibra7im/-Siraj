import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:my_app/data/models/app_release_info.dart';
import 'package:package_info_plus/package_info_plus.dart';

enum UpdateStatus {
  updateAvailable,
  upToDate,
  error,
}

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.status,
    required this.currentVersion,
    this.releaseInfo,
    this.errorMessage,
  });

  final UpdateStatus status;
  final String currentVersion;
  final AppReleaseInfo? releaseInfo;
  final String? errorMessage;
}

/// Independent service that checks GitHub Releases for newer app versions
/// using Semantic Versioning (`Major.Minor.Patch+Build`).
class UpdateService {
  UpdateService({
    this.owner = 'IbrIx-ibra7im',
    this.repo = '-Siraj',
    http.Client? httpClient,
    Future<String> Function()? currentVersionLoader,
  })  : _httpClient = httpClient ?? http.Client(),
        _currentVersionLoader = currentVersionLoader;

  final String owner;
  final String repo;
  final http.Client _httpClient;
  final Future<String> Function()? _currentVersionLoader;

  Uri get latestReleaseUri => Uri.parse(
        'https://api.github.com/repos/$owner/$repo/releases/latest',
      );

  /// Reads the installed application version (`version+build` or `version`)
  /// using `package_info_plus`.
  Future<String> getCurrentVersion() async {
    if (_currentVersionLoader != null) {
      return AppReleaseInfo.cleanVersion(await _currentVersionLoader());
    }
    try {
      final info = await PackageInfo.fromPlatform();
      final v = info.version.trim();
      final b = info.buildNumber.trim();
      if (b.isNotEmpty && b != '0') {
        return AppReleaseInfo.cleanVersion('$v+$b');
      }
      return AppReleaseInfo.cleanVersion(v);
    } catch (_) {
      return '1.0.0';
    }
  }

  /// Parses SemVer string (`Major.Minor.Patch+Build`) into `[major, minor, patch, build]`.
  static List<int> parseSemVer(String raw) {
    final cleaned = AppReleaseInfo.cleanVersion(raw);
    final buildSplit = cleaned.split('+');
    final corePart = buildSplit.first.split('-').first; // strip pre-release tag
    final buildNum =
        buildSplit.length > 1 ? (int.tryParse(buildSplit[1].trim()) ?? 0) : 0;

    final segments = corePart.split('.');
    int parseSeg(int index) {
      if (index >= segments.length) return 0;
      final digits = RegExp(r'\d+').firstMatch(segments[index])?.group(0);
      return int.tryParse(digits ?? '') ?? 0;
    }

    return [parseSeg(0), parseSeg(1), parseSeg(2), buildNum];
  }

  /// Returns `> 0` if [a] is newer than [b], `0` if equal, `< 0` if older.
  /// Note: when comparing `1.1.0` against `1.0.0+1`, core `Major.Minor.Patch`
  /// takes precedence; `build` is only compared when core numbers match.
  static int compareVersions(String a, String b) {
    final va = parseSemVer(a);
    final vb = parseSemVer(b);
    for (var i = 0; i < 3; i++) {
      if (va[i] != vb[i]) return va[i].compareTo(vb[i]);
    }
    // Only compare build number if both versions explicitly carry one
    final aHasBuild = a.contains('+');
    final bHasBuild = b.contains('+');
    if (aHasBuild && bHasBuild && va[3] != vb[3]) {
      return va[3].compareTo(vb[3]);
    }
    return 0;
  }

  static bool isNewerVersion(String latest, String current) {
    return compareVersions(latest, current) > 0;
  }

  /// Fetches the latest GitHub release and compares it against the installed version.
  /// Never throws; returns [UpdateStatus.error] on network or API failures.
  Future<UpdateCheckResult> checkForUpdate({bool isOnline = true}) async {
    final currentVersion = await getCurrentVersion();

    if (!isOnline) {
      return UpdateCheckResult(
        status: UpdateStatus.error,
        currentVersion: currentVersion,
        errorMessage: 'offline',
      );
    }

    try {
      final response = await _httpClient.get(
        latestReleaseUri,
        headers: const {
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'Siraj-Flutter-App',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) {
          final release = AppReleaseInfo.fromGitHubJson(decoded);
          final newer = isNewerVersion(release.version, currentVersion);
          return UpdateCheckResult(
            status:
                newer ? UpdateStatus.updateAvailable : UpdateStatus.upToDate,
            currentVersion: currentVersion,
            releaseInfo: release,
          );
        }
      }

      return UpdateCheckResult(
        status: UpdateStatus.error,
        currentVersion: currentVersion,
        errorMessage: 'HTTP ${response.statusCode}',
      );
    } catch (e) {
      return UpdateCheckResult(
        status: UpdateStatus.error,
        currentVersion: currentVersion,
        errorMessage: e.toString(),
      );
    }
  }
}
