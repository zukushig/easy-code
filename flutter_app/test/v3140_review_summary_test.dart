import 'package:flutter_test/flutter_test.dart';
import 'package:inkweave_codetree/data/ai_chat_service.dart';
import 'package:inkweave_codetree/data/review_scheduler.dart';
import 'package:inkweave_codetree/screens/dict_screen.dart';

void main() {
  group('v3.14 ReviewDueSummary & Round 2 helpers', () {
    final now = DateTime.utc(2027, 1, 2, 12, 0);

    test('summarizeDue splits current pack, other pack, and term items', () {
      final duePast = now.subtract(const Duration(hours: 2));
      final dueFuture = now.add(const Duration(days: 2));

      final states = <String, ReviewState>{
        't_curr': ReviewState(
          topicId: 't_curr',
          dueAt: duePast,
          lastReviewedAt: duePast,
          stabilityDays: 1,
          difficulty: 5,
          reps: 1,
          lapses: 0,
        ),
        't_other': ReviewState(
          topicId: 't_other',
          dueAt: duePast,
          lastReviewedAt: duePast,
          stabilityDays: 1,
          difficulty: 5,
          reps: 1,
          lapses: 0,
        ),
        'term:var': ReviewState(
          topicId: 'term:var',
          dueAt: duePast,
          lastReviewedAt: duePast,
          stabilityDays: 1,
          difficulty: 5,
          reps: 1,
          lapses: 0,
        ),
        't_future': ReviewState(
          topicId: 't_future',
          dueAt: dueFuture,
          lastReviewedAt: now,
          stabilityDays: 2,
          difficulty: 5,
          reps: 1,
          lapses: 0,
        ),
      };

      final summary = ReviewScheduler.summarizeDue(
        states,
        currentPackTopicIds: {'t_curr'},
        now: now,
      );

      expect(summary.currentPackTopicDue, 1);
      expect(summary.otherPackTopicDue, 1);
      expect(summary.termDue, 1);
      expect(summary.totalDue, 3);
    });

    test('DictScreen.isPlaceholderDefinition flags empty and template text', () {
      expect(DictScreen.isPlaceholderDefinition(''), isTrue);
      expect(DictScreen.isPlaceholderDefinition('   '), isTrue);
      expect(DictScreen.isPlaceholderDefinition('循环相关核心概念：循环'), isTrue);
      expect(DictScreen.isPlaceholderDefinition('用于重复执行一段代码块。'), isFalse);
    });

    test('AiServiceState exposes expected Chinese labels', () {
      expect(AiServiceState.unconfigured.label, '尚未连接模型');
      expect(AiServiceState.connecting.label, '连接中');
      expect(AiServiceState.connected.label, '已连接');
      expect(AiServiceState.failed.label, '连接失败');
    });
  });
}
