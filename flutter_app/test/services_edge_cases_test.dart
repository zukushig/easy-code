import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkweave_codetree/data/ai_chat_service.dart';
import 'package:inkweave_codetree/data/github_easy_code_repo.dart';
import 'package:inkweave_codetree/data/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LocalStore corruption recovery', () {
    test(
        'recovers safely from corrupted JSON in topicNotes and active pack cache',
        () async {
      SharedPreferences.setMockInitialValues({
        'state_topic_notes_json': '{not-valid-json',
        'cache_active_pack_bundle_json': '{broken',
      });
      final store = await LocalStore.open();
      expect(store.topicNotes, isEmpty);
      expect(store.cachedActivePackBundle, isNull);
    });

    test('rejects invalid backup JSON without mutating existing data',
        () async {
      SharedPreferences.setMockInitialValues({});
      final store = await LocalStore.open();
      await store.setMasteredIds({'t1'});
      await store.setDailyGoal(6);

      expect(await store.importBackupJson('not json'), isFalse);
      expect(await store.importBackupJson('[1, 2, 3]'), isFalse);
      expect(store.masteredIds, {'t1'});
      expect(store.dailyGoal, 6);
    });
  });

  group('GitHubEasyCodeRepo edge cases', () {
    test('returns notModified on HTTP 304 and forwards normalized ETag',
        () async {
      String? sentIfNoneMatch;
      final client = MockClient((request) async {
        sentIfNoneMatch = request.headers['If-None-Match'];
        return http.Response('', 304);
      });
      final result = await GitHubEasyCodeRepo.fetchTechHotspots(
        currentEtag: 'W/"etag-v1"',
        client: client,
      );
      expect(sentIfNoneMatch, '"etag-v1"');
      expect(result.status, HotspotFetchStatus.notModified);
    });

    test('falls back gracefully on HTTP 500 response', () async {
      final client =
          MockClient((_) async => http.Response('server error', 500));
      final result = await GitHubEasyCodeRepo.fetchTechHotspots(client: client);
      expect(result.status, HotspotFetchStatus.fallback);
      expect(result.errorMessage, contains('500'));
    });

    test('filters out unsafe non-https hotspot entries', () async {
      final client = MockClient((_) async {
        final body = jsonEncode({
          'items': [
            {
              'id': 'safe',
              'title': 'Safe',
              'url': 'https://example.com/safe',
              'source': 'Blog',
              'publishedAt': '2026-12-27',
              'summary': 'ok',
            },
            {
              'id': 'unsafe',
              'title': 'Unsafe',
              'url': 'http://example.com/insecure',
              'source': 'Blog',
              'publishedAt': '2026-12-27',
              'summary': 'no',
            },
          ],
        });
        return http.Response(body, 200, headers: {'etag': '"fresh-1"'});
      });
      final result = await GitHubEasyCodeRepo.fetchTechHotspots(client: client);
      expect(result.status, HotspotFetchStatus.updated);
      expect(result.items.map((e) => e.id).toList(), ['safe']);
      expect(result.etag, 'fresh-1');
    });
  });

  group('AiChatService fallbacks', () {
    test('returns offline fallback when config is missing', () async {
      final reply = await AiChatService.ask(
        question: '什么是异步',
        selectedTopics: const [],
        config: const AiEndpointConfig(),
      );
      expect(reply.isLive, isFalse);
      expect(reply.content, contains('什么是异步'));
    });

    test('falls back on HTTP 500 and empty choices payload', () async {
      const cfg = AiEndpointConfig(
        baseUrl: 'https://api.example.com',
        model: 'gpt-4o-mini',
        apiKey: 'sk-test',
      );
      final errClient = MockClient((_) async => http.Response('err', 500));
      final errReply = await AiChatService.ask(
        question: '测试错误',
        selectedTopics: const [],
        config: cfg,
        client: errClient,
      );
      expect(errReply.isLive, isFalse);
      expect(errReply.errorMessage, contains('500'));

      final emptyClient = MockClient(
        (_) async => http.Response(jsonEncode({'choices': []}), 200),
      );
      final emptyReply = await AiChatService.ask(
        question: '测试空响应',
        selectedTopics: const [],
        config: cfg,
        client: emptyClient,
      );
      expect(emptyReply.isLive, isFalse);
      expect(emptyReply.errorMessage, isNotNull);
    });
  });
}
