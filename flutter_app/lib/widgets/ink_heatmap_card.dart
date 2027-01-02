import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../data/review_scheduler.dart';
import 'grouped_card.dart';

/// 极简水墨风格 90 天复习节奏热力图 + 统一今日到期复习汇总（微课 + 术语）。
/// 纯粹基于已有 `reviewStates` 计算，无需额外备份字段迁移或第三方依赖。
class InkHeatmapCard extends StatelessWidget {
  const InkHeatmapCard({
    super.key,
    required this.reviewStates,
    this.now,
    this.onTapDueFilter,
  });

  static const int weeks = 13;
  static const int daysPerWeek = 7;
  static const int totalDays = weeks * daysPerWeek; // 91 天（约 90 天）

  final Map<String, ReviewState> reviewStates;
  final DateTime? now;
  final VoidCallback? onTapDueFilter;

  static DateTime _dayKey(DateTime dt) {
    final local = dt.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final refNow = (now ?? DateTime.now()).toUtc();
    final today = _dayKey(refNow);

    final summary = ReviewScheduler.summarizeDue(
      reviewStates,
      currentPackTopicIds: const {},
      now: refNow,
    );
    final dueTopics = summary.currentPackTopicDue + summary.otherPackTopicDue;
    final dueTerms = summary.termDue;
    final countsByDay = <DateTime, int>{};

    for (final state in reviewStates.values) {
      if (state.reps > 0) {
        final d = _dayKey(state.lastReviewedAt);
        countsByDay[d] = (countsByDay[d] ?? 0) + 1;
      }
    }

    final totalDue = dueTopics + dueTerms;
    final estMinutes = totalDue == 0
        ? 0
        : math.max(1, (dueTopics * 1.5 + dueTerms * 0.5).ceil());

    final startDay = today.subtract(const Duration(days: totalDays - 1));
    int activeDays = 0;
    final grid = <List<int>>[];
    for (int w = 0; w < weeks; w++) {
      final col = <int>[];
      for (int d = 0; d < daysPerWeek; d++) {
        final day = startDay.add(Duration(days: w * daysPerWeek + d));
        final c = countsByDay[day] ?? 0;
        if (c > 0) activeDays += 1;
        col.add(c);
      }
      grid.add(col);
    }

    // 宣纸 → 淡墨 → 浓墨 → 焦墨（深色模式为玄墨 → 月白）
    Color cellColor(int count) {
      if (isDark) {
        if (count <= 0) return const Color(0xFF1D2024);
        if (count == 1) return const Color(0xFF454B54);
        if (count <= 3) return const Color(0xFF90969E);
        return const Color(0xFFECE7DC);
      } else {
        if (count <= 0) return const Color(0xFFEFEAE0);
        if (count == 1) return const Color(0xFFB5B2AA);
        if (count <= 3) return const Color(0xFF696760);
        return const Color(0xFF1E1D1B);
      }
    }

    return Semantics(
      label: '近 90 天活跃 $activeDays 天，跨包待复习 $totalDue 项',
      child: GroupedCard(
      onTap: (totalDue > 0 && onTapDueFilter != null) ? onTapDueFilter : null,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  totalDue > 0
                      ? '今日待复习 $totalDue 项 · 约 $estMinutes 分钟'
                      : '近 90 天学习节律',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '活跃 $activeDays 天',
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (totalDue > 0) ...[
            const SizedBox(height: 4),
            Text(
              '跨包待复习 · 微课节点 $dueTopics · 术语词条 $dueTerms',
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 3.0;
              final available = constraints.maxWidth - gap * (weeks - 1);
              final cellSize = (available / weeks).clamp(6.0, 14.0);
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (int w = 0; w < weeks; w++)
                    Column(
                      children: [
                        for (int d = 0; d < daysPerWeek; d++)
                          Container(
                            width: cellSize,
                            height: cellSize,
                            margin: EdgeInsets.only(
                              bottom: d == daysPerWeek - 1 ? 0 : gap,
                            ),
                            decoration: BoxDecoration(
                              color: cellColor(grid[w][d]),
                              borderRadius: BorderRadius.circular(2.5),
                            ),
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '近 90 天 · 按每日学习/复习次数着色',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '少',
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 4),
              for (final lv in const [0, 1, 2, 4])
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 3),
                  decoration: BoxDecoration(
                    color: cellColor(lv),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              const SizedBox(width: 1),
              Text(
                '多',
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}
