import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'github_easy_code_repo.dart';

/// GitHub Release 中的单个 APK 资产。
class AppReleaseAsset {
  const AppReleaseAsset({
    required this.name,
    required this.downloadUrl,
    required this.sizeBytes,
  });

  final String name;
  final String downloadUrl;
  final int sizeBytes;

  String get abiLabel {
    final lower = name.toLowerCase();
    if (lower.contains('arm64-v8a') || lower.contains('arm64')) {
      return 'arm64-v8a（推荐）';
    }
    if (lower.contains('armeabi-v7a') || lower.contains('armeabi')) {
      return 'armeabi-v7a（旧设备）';
    }
    if (lower.contains('x86_64')) return 'x86_64（模拟器）';
    if (lower.contains('universal') || lower == 'app-release.apk') return '通用包（全架构）';
    return 'Android APK';
  }

  String get sizeLabel {
    if (sizeBytes <= 0) return '';
    final mb = sizeBytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  int get sortPriority {
    final lower = name.toLowerCase();
    if (lower.contains('arm64-v8a') || lower.contains('arm64')) return 0;
    if (lower.contains('universal') || lower == 'app-release.apk') return 1;
    if (lower.contains('armeabi-v7a') || lower.contains('armeabi')) return 2;
    if (lower.contains('x86_64')) return 3;
    return 4;
  }
}

/// GitHub Latest Release 解析结果。
class AppReleaseInfo {
  const AppReleaseInfo({
    required this.tagName,
    required this.name,
    required this.body,
    required this.htmlUrl,
    required this.publishedAt,
    required this.apkAssets,
  });

  final String tagName;
  final String name;
  final String body;
  final String htmlUrl;
  final String publishedAt;
  final List<AppReleaseAsset> apkAssets;
}

enum AppUpdateStatus { upToDate, updateAvailable, failed }

class AppUpdateCheckResult {
  const AppUpdateCheckResult({
    required this.status,
    this.release,
    this.message,
  });

  final AppUpdateStatus status;
  final AppReleaseInfo? release;
  final String? message;
}

/// GitHub Release 自动检测更新服务（零额外原生插件，HTTPS-only，仅解析官方 Releases API）。
class AppUpdateService {
  AppUpdateService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
    this.maxResponseBytes = 2 * 1024 * 1024,
    this.latestReleaseApiUrl =
        'https://api.github.com/repos/zukushig/easy-code/releases/latest',
  }) : _client = client;

  final http.Client? _client;
  final Duration timeout;
  final int maxResponseBytes;
  final String latestReleaseApiUrl;

  static final RegExp _semverPattern = RegExp(r'v?(\d+)\.(\d+)\.(\d+)');

  /// 解析 `v3.3.0+30300` / `3.4.0` 为三段整数；解析失败返回 `null`。
  static List<int>? parseSemver(String raw) {
    final m = _semverPattern.firstMatch(raw.trim());
    if (m == null) return null;
    return [
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    ];
  }

  /// 比较两个语义化版本号：`> 0` 表示 `a > b`，`0` 表示相等，`< 0` 表示 `a < b`。
  static int compareVersions(String a, String b) {
    final pa = parseSemver(a);
    final pb = parseSemver(b);
    if (pa == null || pb == null) return 0;
    for (var i = 0; i < 3; i++) {
      if (pa[i] != pb[i]) return pa[i].compareTo(pb[i]);
    }
    return 0;
  }

  static bool isNewerVersion(String latestTag, String currentVersion) =>
      compareVersions(latestTag, currentVersion) > 0;

  /// 解析 GitHub `/releases/latest` JSON，仅保留合法 HTTPS 的 `.apk` 资产。
  static AppReleaseInfo? parseLatestRelease(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return null;
      final tagName = (decoded['tag_name'] ?? '').toString().trim();
      if (tagName.isEmpty) return null;
      final htmlUrl = (decoded['html_url'] ?? '').toString().trim();
      final safeHtmlUrl = GitHubEasyCodeRepo.isSafeHttpsUrl(htmlUrl)
          ? htmlUrl
          : '${GitHubEasyCodeRepo.repoUrl}/releases/latest';
      final rawAssets = decoded['assets'];
      final apks = <AppReleaseAsset>[];
      if (rawAssets is List) {
        for (final item in rawAssets) {
          if (item is! Map) continue;
          final assetName = (item['name'] ?? '').toString().trim();
          final downloadUrl =
              (item['browser_download_url'] ?? '').toString().trim();
          final size = item['size'] is num ? (item['size'] as num).toInt() : 0;
          if (!assetName.toLowerCase().endsWith('.apk')) continue;
          if (!GitHubEasyCodeRepo.isSafeHttpsUrl(downloadUrl)) continue;
          apks.add(
            AppReleaseAsset(
              name: assetName,
              downloadUrl: downloadUrl,
              sizeBytes: size,
            ),
          );
        }
      }
      apks.sort((a, b) => a.sortPriority.compareTo(b.sortPriority));
      return AppReleaseInfo(
        tagName: tagName,
        name: (decoded['name'] ?? tagName).toString().trim(),
        body: (decoded['body'] ?? '').toString().trim(),
        htmlUrl: safeHtmlUrl,
        publishedAt: (decoded['published_at'] ?? '').toString().trim(),
        apkAssets: apks,
      );
    } catch (_) {
      return null;
    }
  }

  Future<AppUpdateCheckResult> checkForUpdate({
    required String currentVersion,
  }) async {
    if (!GitHubEasyCodeRepo.isSafeHttpsUrl(latestReleaseApiUrl)) {
      return const AppUpdateCheckResult(
        status: AppUpdateStatus.failed,
        message: '更新源地址仅支持 HTTPS',
      );
    }

    final httpClient = _client ?? http.Client();
    final shouldClose = _client == null;
    try {
      final request = http.Request('GET', Uri.parse(latestReleaseApiUrl))
        ..followRedirects = false
        ..headers.addAll(const {
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'InkWeave-CodeTree-Flutter/3.16.1',
        });
      final streamed = await httpClient.send(request).timeout(timeout);
      if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
        final sub = streamed.stream.listen((_) {});
        await sub.cancel().timeout(
          const Duration(milliseconds: 200),
          onTimeout: () {},
        );
        return AppUpdateCheckResult(
          status: AppUpdateStatus.failed,
          message: '检查失败（HTTP ${streamed.statusCode}）',
        );
      }
      final buffer = <int>[];
      final completer = Completer<List<int>>();
      late final StreamSubscription<List<int>> sub;
      sub = streamed.stream.listen(
        (chunk) {
          if (buffer.length + chunk.length > maxResponseBytes) {
            sub.cancel();
            if (!completer.isCompleted) {
              completer.completeError(const FormatException('response too large'));
            }
            return;
          }
          buffer.addAll(chunk);
        },
        onDone: () {
          if (!completer.isCompleted) completer.complete(buffer);
        },
        onError: (Object e, StackTrace st) {
          if (!completer.isCompleted) completer.completeError(e, st);
        },
        cancelOnError: true,
      );
      final bytes = await completer.future.timeout(
        timeout,
        onTimeout: () {
          sub.cancel();
          throw TimeoutException('update response timeout');
        },
      );
      final release = parseLatestRelease(utf8.decode(bytes));
      if (release == null) {
        return const AppUpdateCheckResult(
          status: AppUpdateStatus.failed,
          message: '更新信息解析失败',
        );
      }
      if (isNewerVersion(release.tagName, currentVersion)) {
        return AppUpdateCheckResult(
          status: AppUpdateStatus.updateAvailable,
          release: release,
        );
      }
      return AppUpdateCheckResult(
        status: AppUpdateStatus.upToDate,
        release: release,
      );
    } catch (_) {
      return const AppUpdateCheckResult(
        status: AppUpdateStatus.failed,
        message: '网络不可用，稍后重试',
      );
    } finally {
      if (shouldClose) httpClient.close();
    }
  }
}
