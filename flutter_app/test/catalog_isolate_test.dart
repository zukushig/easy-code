import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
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
}
