import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.currentVersion,
    this.latestVersion,
    this.releaseName,
    this.releaseUrl,
    this.publishedAt,
    this.updateAvailable = false,
    this.error,
  });

  final String currentVersion;
  final String? latestVersion;
  final String? releaseName;
  final String? releaseUrl;
  final DateTime? publishedAt;
  final bool updateAvailable;
  final String? error;

  bool get hasError => error != null;
}

/// Checks the public GitHub releases API. No telemetry is sent; the request is
/// only made after an explicit user action.
class UpdateService {
  UpdateService({
    http.Client? client,
    this.releasesUrl =
        'https://api.github.com/repos/kmk00/Andillo/releases/latest',
    this.currentVersion,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String releasesUrl;
  final String? currentVersion;
  final Duration timeout;

  Future<UpdateCheckResult> check() async {
    final version = currentVersion ?? await _packageVersion();
    try {
      final response = await _client
          .get(
            Uri.parse(releasesUrl),
            headers: const {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'Andillo-update-check',
            },
          )
          .timeout(timeout);
      if (response.statusCode != 200) {
        return UpdateCheckResult(
          currentVersion: version,
          error: 'GitHub returned HTTP ${response.statusCode}',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        return UpdateCheckResult(
          currentVersion: version,
          error: 'Unexpected GitHub response',
        );
      }
      final release = Map<String, dynamic>.from(decoded);
      final tag = '${release['tag_name'] ?? ''}'.trim();
      final latest = tag.replaceFirst(RegExp('^v'), '');
      if (latest.isEmpty) {
        return UpdateCheckResult(
          currentVersion: version,
          error: 'The latest release has no tag name',
        );
      }
      final published = DateTime.tryParse('${release['published_at'] ?? ''}');
      return UpdateCheckResult(
        currentVersion: version,
        latestVersion: latest,
        releaseName: release['name'] as String?,
        releaseUrl: release['html_url'] as String?,
        publishedAt: published,
        updateAvailable: isNewer(latest, version),
      );
    } on TimeoutException {
      return UpdateCheckResult(
        currentVersion: version,
        error: 'The update check timed out',
      );
    } on Object catch (error) {
      return UpdateCheckResult(
        currentVersion: version,
        error: 'Could not reach GitHub: $error',
      );
    }
  }

  Future<String> _packageVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return info.buildNumber.isEmpty
          ? info.version
          : '${info.version}+${info.buildNumber}';
    } on Object {
      return '0.0.0';
    }
  }

  /// Compares dotted numeric versions. A missing/invalid part is treated as 0.
  static bool isNewer(String candidate, String current) {
    final latest = _parts(candidate);
    final installed = _parts(current);
    for (var index = 0; index < 3; index++) {
      if (latest[index] != installed[index]) {
        return latest[index] > installed[index];
      }
    }
    return false;
  }

  static List<int> _parts(String version) {
    final match = RegExp(r'(\d+)(?:\.(\d+))?(?:\.(\d+))?').firstMatch(version);
    if (match == null) {
      return const [0, 0, 0];
    }
    return [
      int.tryParse(match.group(1) ?? '') ?? 0,
      int.tryParse(match.group(2) ?? '') ?? 0,
      int.tryParse(match.group(3) ?? '') ?? 0,
    ];
  }
}

final Provider<UpdateService> updateServiceProvider = Provider<UpdateService>(
  (ref) => UpdateService(),
);
