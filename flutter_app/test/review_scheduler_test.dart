import 'package:flutter_test/flutter_test.dart';
import 'package:inkweave_codetree/data/local_store.dart';
import 'package:inkweave_codetree/data/review_scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ReviewScheduler (DSR)', () {
    final baseTime = DateTime.utc(2026, 12, 27, 10, 0);

    test('schedules initial intervals in increasing order across grades', () {
      final again = ReviewScheduler.schedule(
        topicId: 't1',
        grade: ReviewGrade.again,
        now: baseTime,
      );
      final hard = ReviewScheduler.schedule(
        topicId: 't1',
        grade: ReviewGrade.hard,
        now: baseTime,
      );
      final good = ReviewScheduler.schedule(
        topicId: 't1',
        grade: ReviewGrade.good,
        now: baseTime,
      );
      final easy = ReviewScheduler.schedule(
        topicId: 't1',
        grade: ReviewGrade.easy,
        now: baseTime,
      );

      expect(again.dueAt.isBefore(hard.dueAt), isTrue);
      expect(hard.dueAt.isBefore(good.dueAt), isTrue);
      expect(good.dueAt.isBefore(easy.dueAt), isTrue);
      expect(again.lapses, 1);
      expect(good.lapses, 0);
    });

    test('expands stability on repeated good reviews and drops on lapse', () {
      var state = ReviewScheduler.schedule(
        topicId: 't2',
        grade: ReviewGrade.good,
        now: baseTime,
      );
      final s1 = state.stabilityDays;
      state = ReviewScheduler.schedule(
        topicId: 't2',
        grade: ReviewGrade.good,
        previous: state,
        now: state.dueAt,
      );
      expect(state.stabilityDays, greaterThan(s1));
      expect(state.reps, 2);

      final lapsed = ReviewScheduler.schedule(
        topicId: 't2',
        grade: ReviewGrade.again,
        previous: state,
        now: state.dueAt,
      );
      expect(lapsed.stabilityDays, lessThan(state.stabilityDays));
      expect(lapsed.lapses, 1);
    });

    test('round-trips ReviewState JSON and filters due cards sorted by urgency',
        () {
      final oldDue = ReviewScheduler.schedule(
        topicId: 'old',
        grade: ReviewGrade.again,
        now: baseTime.subtract(const Duration(days: 2)),
      );
      final recentDue = ReviewScheduler.schedule(
        topicId: 'recent',
        grade: ReviewGrade.hard,
        now: baseTime.subtract(const Duration(hours: 30)),
      );
      final future = ReviewScheduler.schedule(
        topicId: 'future',
        grade: ReviewGrade.easy,
        now: baseTime,
      );

      final restored = ReviewState.fromJson(oldDue.toJson());
      expect(restored.topicId, 'old');
      expect(restored.stabilityDays, closeTo(oldDue.stabilityDays, 0.001));

      final due = ReviewScheduler.dueTopicIds(
        {'old': restored, 'recent': recentDue, 'future': future},
        now: baseTime,
      );
      expect(due, ['old', 'recent']);
    });

    test('persists reviewStates in LocalStore and includes them in backup JSON',
        () async {
      SharedPreferences.setMockInitialValues({});
      final store = await LocalStore.open();
      final scheduled = ReviewScheduler.schedule(
        topicId: 't_persist',
        grade: ReviewGrade.good,
        now: baseTime,
      );
      await store.setReviewStates({'t_persist': scheduled});
      expect(store.reviewStates['t_persist']?.reps, 1);

      final backup = store.exportBackupJson();
      await store.setReviewStates({});
      expect(store.reviewStates, isEmpty);

      expect(await store.importBackupJson(backup), isTrue);
      expect(store.reviewStates['t_persist']?.topicId, 't_persist');
      expect(
        store.reviewStates['t_persist']?.stabilityDays,
        closeTo(scheduled.stabilityDays, 0.001),
      );
    });
  });
}
