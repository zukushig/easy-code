import 'dart:math' as math;

/// 复习评分等级（借鉴 Anki / FSRS 四档评分设计）。
enum ReviewGrade { again, hard, good, easy }

/// 单个知识节点的记忆状态（简化版 DSR 三分量模型：Difficulty / Stability / Retrievability）。
class ReviewState {
  const ReviewState({
    required this.topicId,
    required this.difficulty,
    required this.stabilityDays,
    required this.reps,
    required this.lapses,
    required this.lastReviewedAt,
    required this.dueAt,
  });

  final String topicId;

  /// 内在难度 [1.0, 10.0]
  final double difficulty;

  /// 记忆稳定性（天数）：从 100% 衰减到 90% 可提取率所需时间
  final double stabilityDays;

  final int reps;
  final int lapses;
  final DateTime lastReviewedAt;
  final DateTime dueAt;

  /// 计算给定时刻的可提取率 R ∈ (0, 1]（FSRS 近似幂律衰减）。
  double retrievabilityAt(DateTime now) {
    final elapsedDays =
        math.max(0.0, now.difference(lastReviewedAt).inMinutes / 1440.0);
    if (stabilityDays <= 0) return 0.0;
    return math
        .pow(1.0 + (elapsedDays / (9.0 * stabilityDays)), -1.0)
        .toDouble();
  }

  bool isDue(DateTime now) => !dueAt.isAfter(now);

  Map<String, dynamic> toJson() => {
        'topicId': topicId,
        'difficulty': difficulty,
        'stabilityDays': stabilityDays,
        'reps': reps,
        'lapses': lapses,
        'lastReviewedAt': lastReviewedAt.toUtc().toIso8601String(),
        'dueAt': dueAt.toUtc().toIso8601String(),
      };

  factory ReviewState.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now().toUtc();
    return ReviewState(
      topicId: json['topicId']?.toString() ?? '',
      difficulty:
          (json['difficulty'] as num?)?.toDouble().clamp(1.0, 10.0) ?? 5.0,
      stabilityDays:
          math.max(0.1, (json['stabilityDays'] as num?)?.toDouble() ?? 1.0),
      reps: (json['reps'] as num?)?.toInt() ?? 0,
      lapses: (json['lapses'] as num?)?.toInt() ?? 0,
      lastReviewedAt:
          DateTime.tryParse(json['lastReviewedAt']?.toString() ?? '')
                  ?.toUtc() ??
              now,
      dueAt: DateTime.tryParse(json['dueAt']?.toString() ?? '')?.toUtc() ?? now,
    );
  }
}

/// 轻量级离线间隔复习调度器，用于接通「翻转自测」与「今日待复习队列」。
class ReviewScheduler {
  const ReviewScheduler._();

  static const int maxIntervalDays = 365;

  static ReviewState schedule({
    required String topicId,
    required ReviewGrade grade,
    ReviewState? previous,
    DateTime? now,
  }) {
    final timestamp = (now ?? DateTime.now()).toUtc();
    if (previous == null) {
      final (initDiff, initStab, initIntervalDays) = switch (grade) {
        ReviewGrade.again => (7.0, 0.4, 0.25),
        ReviewGrade.hard => (6.0, 1.0, 1.0),
        ReviewGrade.good => (5.0, 2.5, 2.5),
        ReviewGrade.easy => (3.5, 5.0, 5.0),
      };
      return ReviewState(
        topicId: topicId,
        difficulty: initDiff,
        stabilityDays: initStab,
        reps: 1,
        lapses: grade == ReviewGrade.again ? 1 : 0,
        lastReviewedAt: timestamp,
        dueAt: timestamp.add(
          Duration(minutes: (initIntervalDays * 1440).round()),
        ),
      );
    }

    final dDelta = switch (grade) {
      ReviewGrade.again => 1.0,
      ReviewGrade.hard => 0.4,
      ReviewGrade.good => -0.15,
      ReviewGrade.easy => -0.6,
    };
    final nextDifficulty = (previous.difficulty + dDelta).clamp(1.0, 10.0);

    final r = previous.retrievabilityAt(timestamp);
    final difficultyFactor = 1.0 + (10.0 - nextDifficulty) * 0.08;
    final lateBonus = r < 0.9 ? (1.0 + (0.9 - r) * 0.5) : 1.0;

    double nextStability;
    int nextLapses = previous.lapses;
    double intervalDays;

    switch (grade) {
      case ReviewGrade.again:
        nextLapses += 1;
        nextStability = math.max(0.4, previous.stabilityDays * 0.45);
        intervalDays = 0.25; // 6 小时后重学，避免永久卡死
      case ReviewGrade.hard:
        nextStability = math.max(previous.stabilityDays + 0.5,
            previous.stabilityDays * 1.2 * lateBonus);
        intervalDays = nextStability.clamp(1.0, maxIntervalDays.toDouble());
      case ReviewGrade.good:
        nextStability = math.max(
          previous.stabilityDays + 1.0,
          previous.stabilityDays * (1.35 + difficultyFactor * 0.45) * lateBonus,
        );
        intervalDays = nextStability.clamp(1.0, maxIntervalDays.toDouble());
      case ReviewGrade.easy:
        nextStability = math.max(
          previous.stabilityDays + 2.0,
          previous.stabilityDays * (1.75 + difficultyFactor * 0.7) * lateBonus,
        );
        intervalDays = nextStability.clamp(1.0, maxIntervalDays.toDouble());
    }

    return ReviewState(
      topicId: topicId,
      difficulty: nextDifficulty,
      stabilityDays: nextStability.clamp(0.4, maxIntervalDays.toDouble()),
      reps: previous.reps + 1,
      lapses: nextLapses,
      lastReviewedAt: timestamp,
      dueAt: timestamp.add(Duration(minutes: (intervalDays * 1440).round())),
    );
  }

  /// 返回已到期且按紧急程度（最早到期优先）排序的节点 ID 列表。
  static List<String> dueTopicIds(
    Map<String, ReviewState> states, {
    DateTime? now,
  }) {
    final timestamp = (now ?? DateTime.now()).toUtc();
    final due = states.values.where((s) => s.isDue(timestamp)).toList()
      ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    return due.map((s) => s.topicId).toList();
  }

  /// 将下次复习间隔格式化为简洁中文标签（如「6小时」「1天」「2.5天」）。
  static String formatInterval(ReviewState state) {
    final minutes = state.dueAt.difference(state.lastReviewedAt).inMinutes;
    if (minutes < 60) {
      return '${math.max(1, minutes)}分钟';
    }
    if (minutes < 1440) {
      final hours = (minutes / 60).round();
      return '$hours小时';
    }
    final days = minutes / 1440;
    if (days >= 30 && days < 365) {
      final months = days / 30;
      return months == months.roundToDouble()
          ? '${months.toInt()}个月'
          : '${months.toStringAsFixed(1)}个月';
    }
    return days == days.roundToDouble()
        ? '${days.toInt()}天'
        : '${days.toStringAsFixed(1)}天';
  }

  /// 预览四个评分等级对应的下次复习间隔标签。
  static Map<ReviewGrade, String> previewIntervals({
    required String topicId,
    ReviewState? previous,
    DateTime? now,
  }) {
    final timestamp = (now ?? DateTime.now()).toUtc();
    return {
      for (final grade in ReviewGrade.values)
        grade: formatInterval(
          schedule(
            topicId: topicId,
            grade: grade,
            previous: previous,
            now: timestamp,
          ),
        ),
    };
  }

  /// 统一统计当前包节点、跨包节点与词条的到期复习数量（R2-01 单一数据源）。
  static ReviewDueSummary summarizeDue(
    Map<String, ReviewState> states, {
    required Set<String> currentPackTopicIds,
    DateTime? now,
  }) {
    final timestamp = (now ?? DateTime.now()).toUtc();
    int currentPackTopicDue = 0;
    int otherPackTopicDue = 0;
    int termDue = 0;
    for (final state in states.values) {
      if (!state.isDue(timestamp)) continue;
      if (state.topicId.startsWith('term:')) {
        termDue += 1;
      } else if (currentPackTopicIds.contains(state.topicId)) {
        currentPackTopicDue += 1;
      } else {
        otherPackTopicDue += 1;
      }
    }
    return ReviewDueSummary(
      currentPackTopicDue: currentPackTopicDue,
      otherPackTopicDue: otherPackTopicDue,
      termDue: termDue,
    );
  }
}

/// 跨入口共用的待复习统计摘要，显式区分当前包 / 跨包 / 术语口径。
class ReviewDueSummary {
  const ReviewDueSummary({
    required this.currentPackTopicDue,
    required this.otherPackTopicDue,
    required this.termDue,
  });

  final int currentPackTopicDue;
  final int otherPackTopicDue;
  final int termDue;

  int get totalDue => currentPackTopicDue + otherPackTopicDue + termDue;
}
