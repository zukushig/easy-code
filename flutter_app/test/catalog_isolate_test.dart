import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkweave_codetree/data/pack_catalog_service.dart';

void main() {
  test('parseCatalogIndexJson parses valid entries and skips empty packId', () {
    const raw = '''
    {
      "packs": [
        {"packId": "lang.python", "titleZh": "Python 核心", "topicCount": 20},
        {"packId": "", "titleZh": "无效空条目"}
      ]
    }
    ''';
    final entries = parseCatalogIndexJson(raw);
    expect(entries.length, 1);
    expect(entries.first.packId, 'lang.python');
    expect(entries.first.titleZh, 'Python 核心');
  });

  test('parseCatalogIndexJson throws FormatException on non-object JSON', () {
    expect(
      () => parseCatalogIndexJson('["not-an-object"]'),
      throwsA(isA<FormatException>()),
    );
  });

  test('describeCatalogError classifies timeout, HTTP 404 and format errors', () {
    expect(
      describeCatalogError(TimeoutException('timeout')),
      contains('超时'),
    );
    expect(
      describeCatalogError(Exception('HTTP 404')),
      contains('HTTP 404'),
    );
    expect(
      describeCatalogError(const FormatException('bad json')),
      contains('JSON 格式异常'),
    );
  });

  test('fetchCatalogWithEtag handles 200 ETag and 304 Not Modified', () async {
    String? seenIfNoneMatch;
    final client200 = MockClient((req) async {
      seenIfNoneMatch = req.headers['If-None-Match'];
      return http.Response(
        jsonEncode({
          'packs': [
            {'packId': 'core.seed', 'titleZh': '种子包', 'topicCount': 6},
          ],
        }),
        200,
        headers: {
          'etag': '"abc-123"',
          'content-type': 'application/json; charset=utf-8',
        },
      );
    });
    final fresh = await PackCatalogService.fetchCatalogWithEtag(
      client: client200,
    );
    expect(seenIfNoneMatch, isNull);
    expect(fresh.notModified, isFalse);
    expect(fresh.etag, '"abc-123"');
    expect(fresh.entries.length, 1);

    final client304 = MockClient((req) async {
      seenIfNoneMatch = req.headers['If-None-Match'];
      return http.Response('', 304);
    });
    final cached = await PackCatalogService.fetchCatalogWithEtag(
      client: client304,
      ifNoneMatch: '"abc-123"',
    );
    expect(seenIfNoneMatch, '"abc-123"');
    expect(cached.notModified, isTrue);
    expect(cached.etag, '"abc-123"');
    expect(cached.entries, isEmpty);
  });

  test('parseCatalogIndexJson returns empty list and trims titles', () {
    expect(parseCatalogIndexJson('{"packs": []}'), isEmpty);
    final trimmed = parseCatalogIndexJson(
      jsonEncode({
        'packs': [
          {'packId': 'ai.evals', 'titleZh': '  评测基准  '},
        ],
      }),
    );
    expect(trimmed.length, 1);
    expect(trimmed.first.titleZh, '评测基准');
  });
}
