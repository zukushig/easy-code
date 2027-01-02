import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../data/review_scheduler.dart';
import '../models/codetree_models.dart';
import '../models/lesson_v2_models.dart';
import '../theme/ink_weave_tokens.dart';
import 'grouped_card.dart';

/// 统一「今日到期复习队列」底部抽屉：
/// 合并当前知识包与跨包的微课节点及 `term:<id>` 术语词条，支持一键聚焦节点或直达微课。
class ReviewQueueSheet extends StatelessWidget {
  const ReviewQueueSheet({
    super.key,
    required this.reviewStates,
    required this.currentTopics,
    this.currentTerms = const [],
    this.lessonsByTopicId = const {},
    this.onFocusTopic,
    this.onOpenLesson,
    this.onOpenTermReview,
    this.now,
  });

  final Map<String, ReviewState> reviewStates;
  final List<TopicItem> currentTopics;
  final List<TermItem> currentTerms;
  final Map<String, LessonV2> lessonsByTopicId;
  final ValueChanged<String>? onFocusTopic;
  final ValueChanged<LessonV2>? onOpenLesson;
  final ValueChanged<String>? onOpenTermReview;
  final DateTime? now;

  static Future<void> show(
    BuildContext context, {
    required Map<String, ReviewState> reviewStates,
    required List<TopicItem> currentTopics,
    List<TermItem> currentTerms = const [],
    Map<String, LessonV2> lessonsByTopicId = const {},
    ValueChanged<String>? onFocusTopic,
    ValueChanged<LessonV2>? onOpenLesson,
    ValueChanged<String>? onOpenTermReview,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReviewQueueSheet(
        reviewStates: reviewStates,
        currentTopics: currentTopics,
        currentTerms: currentTerms,
        lessonsByTopicId: lessonsByTopicId,
        onFocusTopic: onFocusTopic,
        onOpenLesson: onOpenLesson,
        onOpenTermReview: onOpenTermReview,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final refNow = (now ?? DateTime.now()).toUtc();
    final topicMap = {for (final t in currentTopics) t.id: t};
    final termMap = {for (final t in currentTerms) t.id: t};

    final dueTopics = <ReviewState>[];
    final dueTerms = <ReviewState>[];
    for (final state in reviewStates.values) {
      if (!state.isDue(refNow)) continue;
      if (state.topicId.startsWith('term:')) {
        dueTerms.add(state);
      } else {
        dueTopics.add(state);
      }
    }
    dueTopics.sort((a, b) => a.dueAt.compareTo(b.dueAt));
    dueTerms.sort((a, b) => a.dueAt.compareTo(b.dueAt));

    final totalDue = dueTopics.length + dueTerms.length;
    final estMinutes = totalDue == 0
        ? 0
        : math.max(1, (dueTopics.length * 1.5 + dueTerms.length * 0.5).ceil());

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(InkWeaveTokens.radiusLarge),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: scheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('今日复习队列', style: textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        totalDue > 0
                            ? '微课节点 ${dueTopics.length} · 术语词条 ${dueTerms.length} · 约 $estMinutes 分钟'
                            : '今日暂无到期复习项',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: '关闭',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          if (totalDue == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Text(
                '当前所有已记录的节点与术语均未到期，可继续探索新节点。',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  if (dueTopics.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                      child: Text(
                        '微课节点（${dueTopics.length}）',
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    for (final item in dueTopics)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _buildDueTopicCard(
                          context,
                          scheme: scheme,
                          textTheme: textTheme,
                          state: item,
                          topic: topicMap[item.topicId],
                        ),
                      ),
                  ],
                  if (dueTerms.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
                      child: Text(
                        '术语词条（${dueTerms.length}）',
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    GroupedCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < dueTerms.length; i++) ...[
                            if (i > 0)
                              Divider(
                                height: 14,
                                thickness: InkWeaveTokens.separatorWidth,
                                color: scheme.outlineVariant
                                    .withValues(alpha: 0.5),
                              ),
                            InkWell(
                              onTap: onOpenTermReview == null
                                  ? null
                                  : () {
                                      final termId = dueTerms[i]
                                          .topicId
                                          .replaceFirst('term:', '');
                                      Navigator.of(context).pop();
                                      onOpenTermReview!(termId);
                                    },
                              borderRadius: BorderRadius.circular(6),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Builder(
                                        builder: (_) {
                                          final rawId = dueTerms[i]
                                              .topicId
                                              .replaceFirst('term:', '');
                                          final matched = termMap[rawId];
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                matched?.localizedName ?? rawId,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.bodyMedium,
                                              ),
                                              Text(
                                                matched != null
                                                    ? '当前知识包 · ${matched.displayName}'
                                                    : '其他知识包 · $rawId',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: scheme.onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '第 ${dueTerms[i].reps + 1} 轮',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    if (onOpenTermReview != null) ...[
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 16,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            '前往「词典」标签页打开对应词条，即可用 FSRS 四档评分复习。',
                            style: textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDueTopicCard(
    BuildContext context, {
    required ColorScheme scheme,
    required TextTheme textTheme,
    required ReviewState state,
    required TopicItem? topic,
  }) {
    final isCurrentPack = topic != null;
    final lesson = isCurrentPack ? lessonsByTopicId[topic.id] : null;
    return GroupedCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      onTap: (isCurrentPack && onFocusTopic != null)
          ? () {
              Navigator.of(context).pop();
              onFocusTopic!(topic.id);
            }
          : null,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCurrentPack ? topic.titleZh : state.topicId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  isCurrentPack
                      ? '当前知识包 · 第 ${state.reps + 1} 轮'
                      : '其他知识包 · 第 ${state.reps + 1} 轮',
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (lesson != null && onOpenLesson != null)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onOpenLesson!(lesson);
              },
              child: const Text('微课'),
            )
          else if (isCurrentPack && onFocusTopic != null)
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
        ],
      ),
    );
  }
}
