import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkweave_codetree/data/app_update_service.dart';

void main() {
  test('AppUpdateService compares semantic versions accurately', () {
    expect(AppUpdateService.isNewerVersion('v3.4.0', 'v3.3.0+30300'), isTrue);
    expect(AppUpdateService.isNewerVersion('v4.0.0', 'v3.9.9'), isTrue);
    expect(AppUpdateService.isNewerVersion('v3.4.0', '3.4.0+30400'), isFalse);
    expect(AppUpdateService.isNewerVersion('v3.2.2', 'v3.4.0'), isFalse);
  });

  test('AppUpdateService parses APKs, prioritizes arm64-v8a, filters unsafe URLs',
      () {
    final payload = jsonEncode({
      'tag_name': 'v3.5.0',
      'name': '玄猫格致 v3.5.0',
      'body': '新增自动更新',
      'html_url': 'https://github.com/zukushig/easy-code/releases/tag/v3.5.0',
      'published_at': '2027-01-03T00:00:00Z',
      'assets': [
        {
          'name': 'app-x86_64-release.apk',
          'browser_download_url': 'https://github.com/a/b/x86_64.apk',
          'size': 20971520,
        },
        {
          'name': 'app-insecure.apk',
          'browser_download_url': 'http://evil.example.com/a.apk',
          'size': 1024,
        },
        {
          'name': 'app-arm64-v8a-release.apk',
          'browser_download_url': 'https://github.com/a/b/arm64.apk',
          'size': 18874368,
        },
        {
          'name': 'checksums.txt',
          'browser_download_url': 'https://github.com/a/b/checksums.txt',
          'size': 512,
        },
        {
          'name': 'app-universal-release.apk',
          'browser_download_url': 'https://github.com/a/b/universal.apk',
          'size': 41943040,
        },
      ],
    });
    final info = AppUpdateService.parseLatestRelease(payload);
    expect(info, isNotNull);
    expect(info!.apkAssets.length, 3);
    expect(info.apkAssets[0].name, 'app-arm64-v8a-release.apk');
    expect(info.apkAssets[1].name, 'app-universal-release.apk');
    expect(info.apkAssets[2].name, 'app-x86_64-release.apk');
  });

  test('AppUpdateService checkForUpdate detects newer release and up-to-date',
      () async {
    final newerClient = MockClient((req) async {
      expect(req.followRedirects, isFalse);
      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'tag_name': 'v3.5.0',
            'body': '更新说明',
            'html_url': 'https://github.com/zukushig/easy-code/releases/tag/v3.5.0',
            'assets': [
              {
                'name': 'app-arm64-v8a-release.apk',
                'browser_download_url':
                    'https://github.com/zukushig/easy-code/releases/download/v3.5.0/app-arm64-v8a-release.apk',
                'size': 15728640,
              },
            ],
          }),
        ),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final svcNew = AppUpdateService(client: newerClient);
    final resNew = await svcNew.checkForUpdate(currentVersion: 'v3.4.0');
    expect(resNew.status, AppUpdateStatus.updateAvailable);
    expect(resNew.release?.tagName, 'v3.5.0');

    final sameClient = MockClient(
      (_) async => http.Response.bytes(
        utf8.encode(jsonEncode({'tag_name': 'v3.4.0', 'assets': []})),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      ),
    );
    final svcSame = AppUpdateService(client: sameClient);
    final resSame = await svcSame.checkForUpdate(currentVersion: 'v3.4.0');
    expect(resSame.status, AppUpdateStatus.upToDate);
  });

  test('AppUpdateService recognizes app-release.apk as universal APK', () {
    const asset = AppReleaseAsset(
      name: 'app-release.apk',
      downloadUrl: 'https://github.com/zukushig/easy-code/releases/download/v3.5.0/app-release.apk',
      sizeBytes: 30 * 1024 * 1024,
    );
    expect(asset.abiLabel, '通用包（全架构）');
    expect(asset.sortPriority, 1);
  });
}
