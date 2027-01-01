import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/codetree_models.dart';
import '../theme/ink_weave_tokens.dart';
import 'grouped_card.dart';

enum _EdgeDirection { prereq, next, related, other }

/// 关系类型归类：前置/后续有方向，其余（related / appliedIn / confusedWith 等）统一视为关联。
bool _isDirectionalRelation(String relation) {
  final r = relation.trim().toLowerCase();
  return r == 'prerequisite' ||
      r == 'prereq' ||
      r == 'requires' ||
      r == 'dependson' ||
      r == 'next' ||
      r == 'leadsto' ||
      r == 'prerequisiteof';
}

/// 确定性径向知识云图（v2.6.0）：中心 + 第一环 6 + 第二环 12（共 19 节点）+ `+N` 聚合提示。
/// 支持展示节点掌握/到期状态与前置/后续/关联关系。
class KnowledgeCloudView extends StatelessWidget {
  const KnowledgeCloudView({
    super.key,
    required this.topics,
    required this.focusedId,
    required this.onSelectTopic,
    this.edges = const [],
    this.masteredIds = const {},
    this.dueIds = const {},
    this.onOpenLesson,
    this.onSearchTerms,
    this.onAskAi,
  });

  static const int maxInnerRing = 6;
  static const int maxOuterRing = 12;
  static const int maxVisibleNodes = 1 + maxInnerRing + maxOuterRing; // 19

  final List<TopicItem> topics;
  final String? focusedId;
  final ValueChanged<String> onSelectTopic;
  final List<PackEdge> edges;
  final Set<String> masteredIds;
  final Set<String> dueIds;
  final ValueChanged<TopicItem>? onOpenLesson;
  final ValueChanged<TopicItem>? onSearchTerms;
  final ValueChanged<TopicItem>? onAskAi;

  @override
  Widget build(BuildContext context) {
    if (topics.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final centerTopic = topics.firstWhere(
      (t) => t.id == focusedId,
      orElse: () => topics.first,
    );

    final prereqIds = <String>{};
    final nextIds = <String>{};
    final relatedIds = <String>{};
    for (final edge in edges) {
      if (edge.from == edge.to) continue;
      if (_isDirectionalRelation(edge.relation)) {
        if (edge.to == centerTopic.id) prereqIds.add(edge.from);
        if (edge.from == centerTopic.id) nextIds.add(edge.to);
      } else {
        if (edge.from == centerTopic.id) relatedIds.add(edge.to);
        if (edge.to == centerTopic.id) relatedIds.add(edge.from);
      }
    }
    relatedIds.removeAll(prereqIds);
    relatedIds.removeAll(nextIds);
    final neighborIds = <String>{...prereqIds, ...nextIds, ...relatedIds};

    final prereqTopics = topics.where((t) => prereqIds.contains(t.id)).toList();
    final nextTopics = topics.where((t) => nextIds.contains(t.id)).toList();
    final relatedTopics =
        topics.where((t) => relatedIds.contains(t.id)).toList();

    final nonCenter = topics.where((t) => t.id != centerTopic.id).toList();
    final connected = nonCenter.where((t) => neighborIds.contains(t.id)).toList();
    final disconnected =
        nonCenter.where((t) => !neighborIds.contains(t.id)).toList();

    final ordered = connected.isNotEmpty
        ? [...connected, ...disconnected]
        : nonCenter;
    final innerRing = ordered.take(maxInnerRing).toList();
    final outerRing =
        ordered.skip(innerRing.length).take(maxOuterRing).toList();
    final overflowCount =
        math.max(0, nonCenter.length - (innerRing.length + outerRing.length));

    _EdgeDirection dirFor(String id) {
      if (nextIds.contains(id)) return _EdgeDirection.next;
      if (prereqIds.contains(id)) return _EdgeDirection.prereq;
      if (relatedIds.contains(id)) return _EdgeDirection.related;
      return _EdgeDirection.other;
    }

    final innerDirections = [for (final t in innerRing) dirFor(t.id)];
    final outerDirections = [for (final t in outerRing) dirFor(t.id)];

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final prereqColor =
        isDark ? const Color(0xFF64D2FF) : const Color(0xFF0A84FF);
    final nextColor = scheme.primary;
    final relatedColor =
        isDark ? const Color(0xFFFFD60A) : const Color(0xFFB25000);
    final dueColor =
        isDark ? const Color(0xFFFF9F0A) : const Color(0xFFD97706);
    final masteredTint = isDark
        ? InkWeaveTokens.darkSuccess.withValues(alpha: 0.16)
        : InkWeaveTokens.lightSuccess.withValues(alpha: 0.12);
    final otherColor = scheme.outline.withValues(alpha: 0.45);
    final hasAnyConnection = connected.isNotEmpty;
    final headerSummary = hasAnyConnection
        ? [
            '前置 ${prereqTopics.length}',
            '后续 ${nextTopics.length}',
            if (relatedTopics.isNotEmpty) '关联 ${relatedTopics.length}',
          ].join(' · ')
        : '轻点节点切换中心';

    final canvasHeight = outerRing.isEmpty ? 220.0 : 300.0;

    return GroupedCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '知识云图 · 依赖路径',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  headerSummary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: textTheme.labelSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: canvasHeight,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                final cx = w / 2;
                final cy = h / 2;
                final innerRadius = outerRing.isEmpty
                    ? math.min(w, h) * 0.34
                    : math.min(w, h) * 0.25;
                final outerRadius = math.min(w, h) * 0.44;

                final innerPositions = <Offset>[
                  for (int i = 0; i < innerRing.length; i++)
                    Offset(
                      cx +
                          innerRadius *
                              math.cos(-math.pi / 2 +
                                  2 *
                                      math.pi *
                                      i /
                                      math.max(1, innerRing.length)),
                      cy +
                          innerRadius *
                              math.sin(-math.pi / 2 +
                                  2 *
                                      math.pi *
                                      i /
                                      math.max(1, innerRing.length)),
                    ),
                ];

                final outerPositions = <Offset>[
                  for (int i = 0; i < outerRing.length; i++)
                    Offset(
                      cx +
                          outerRadius *
                              math.cos(-math.pi / 2 +
                                  math.pi / math.max(1, outerRing.length) +
                                  2 *
                                      math.pi *
                                      i /
                                      math.max(1, outerRing.length)),
                      cy +
                          outerRadius *
                              math.sin(-math.pi / 2 +
                                  math.pi / math.max(1, outerRing.length) +
                                  2 *
                                      math.pi *
                                      i /
                                      math.max(1, outerRing.length)),
                    ),
                ];

                return Stack(
                  children: [
                    RepaintBoundary(
                      child: CustomPaint(
                        size: Size(w, h),
                        painter: _CloudEdgePainter(
                          center: Offset(cx, cy),
                          targets: [...innerPositions, ...outerPositions],
                          directions: [...innerDirections, ...outerDirections],
                          prereqColor: prereqColor,
                          nextColor: nextColor,
                          relatedColor: relatedColor,
                          otherColor: otherColor,
                        ),
                      ),
                    ),
                    // 第二环节点（最多 12 个）
                    for (int i = 0; i < outerRing.length; i++)
                      _buildRingNode(
                        topic: outerRing[i],
                        position: outerPositions[i],
                        direction: outerDirections[i],
                        width: 68,
                        height: 30,
                        fontSize: 10,
                        scheme: scheme,
                        prereqColor: prereqColor,
                        nextColor: nextColor,
                        relatedColor: relatedColor,
                        dueColor: dueColor,
                        masteredTint: masteredTint,
                      ),
                    // 第一环节点（最多 6 个）
                    for (int i = 0; i < innerRing.length; i++)
                      _buildRingNode(
                        topic: innerRing[i],
                        position: innerPositions[i],
                        direction: innerDirections[i],
                        width: 84,
                        height: 38,
                        fontSize: 11,
                        scheme: scheme,
                        prereqColor: prereqColor,
                        nextColor: nextColor,
                        relatedColor: relatedColor,
                        dueColor: dueColor,
                        masteredTint: masteredTint,
                      ),
                    // 中心聚焦节点
                    Positioned(
                      left: cx - 50,
                      top: cy - 24,
                      child: Container(
                        width: 100,
                        height: 48,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius:
                              BorderRadius.circular(InkWeaveTokens.radiusPill),
                        ),
                        child: Text(
                          centerTopic.titleZh,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: scheme.onPrimary,
                          ),
                        ),
                      ),
                    ),
                    if (overflowCount > 0)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(
                              InkWeaveTokens.radiusTag,
                            ),
                            border: Border.all(
                              color: scheme.outline.withValues(alpha: 0.35),
                              width: InkWeaveTokens.separatorWidth,
                            ),
                          ),
                          child: Text(
                            '+$overflowCount',
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          if (prereqTopics.isNotEmpty ||
              nextTopics.isNotEmpty ||
              relatedTopics.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in prereqTopics.take(3))
                  ActionChip(
                    label:
                        Text('前置 · ${t.titleZh}', style: textTheme.labelSmall),
                    side: BorderSide(color: prereqColor.withValues(alpha: 0.6)),
                    shape: const StadiumBorder(),
                    onPressed: () => onSelectTopic(t.id),
                  ),
                for (final t in nextTopics.take(3))
                  ActionChip(
                    label:
                        Text('后续 · ${t.titleZh}', style: textTheme.labelSmall),
                    side: BorderSide(color: nextColor.withValues(alpha: 0.5)),
                    shape: const StadiumBorder(),
                    onPressed: () => onSelectTopic(t.id),
                  ),
                for (final t in relatedTopics.take(3))
                  ActionChip(
                    label:
                        Text('关联 · ${t.titleZh}', style: textTheme.labelSmall),
                    side:
                        BorderSide(color: relatedColor.withValues(alpha: 0.6)),
                    shape: const StadiumBorder(),
                    onPressed: () => onSelectTopic(t.id),
                  ),
              ],
            ),
          ],
          if (onOpenLesson != null ||
              onSearchTerms != null ||
              onAskAi != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(InkWeaveTokens.radiusSmall),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '当前：${centerTopic.titleZh}',
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                  if (onOpenLesson != null)
                    ActionChip(
                      label: const Text('进入微课'),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => onOpenLesson!(centerTopic),
                    ),
                  if (onSearchTerms != null)
                    ActionChip(
                      label: const Text('查关联词'),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => onSearchTerms!(centerTopic),
                    ),
                  if (onAskAi != null)
                    ActionChip(
                      label: const Text('问 AI'),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => onAskAi!(centerTopic),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRingNode({
    required TopicItem topic,
    required Offset position,
    required _EdgeDirection direction,
    required double width,
    required double height,
    required double fontSize,
    required ColorScheme scheme,
    required Color prereqColor,
    required Color nextColor,
    required Color relatedColor,
    required Color dueColor,
    required Color masteredTint,
  }) {
    final isMastered = masteredIds.contains(topic.id);
    final isDue = dueIds.contains(topic.id);
    final borderColor = isDue
        ? dueColor.withValues(alpha: 0.85)
        : switch (direction) {
            _EdgeDirection.prereq => prereqColor.withValues(alpha: 0.7),
            _EdgeDirection.next => nextColor.withValues(alpha: 0.55),
            _EdgeDirection.related => relatedColor.withValues(alpha: 0.7),
            _EdgeDirection.other => scheme.outline.withValues(alpha: 0.35),
          };
    return Positioned(
      left: position.dx - width / 2,
      top: position.dy - height / 2,
      child: GestureDetector(
        onTap: () => onSelectTopic(topic.id),
        child: Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: isMastered ? masteredTint : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(InkWeaveTokens.radiusPill),
            border: Border.all(
              color: borderColor,
              width: (isDue || direction != _EdgeDirection.other)
                  ? 1.2
                  : InkWeaveTokens.separatorWidth,
            ),
          ),
          child: Text(
            topic.titleZh,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isMastered ? FontWeight.w600 : FontWeight.w500,
              color: scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _CloudEdgePainter extends CustomPainter {
  const _CloudEdgePainter({
    required this.center,
    required this.targets,
    required this.directions,
    required this.prereqColor,
    required this.nextColor,
    required this.relatedColor,
    required this.otherColor,
  });

  final Offset center;
  final List<Offset> targets;
  final List<_EdgeDirection> directions;
  final Color prereqColor;
  final Color nextColor;
  final Color relatedColor;
  final Color otherColor;

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < targets.length; i++) {
      final dir = i < directions.length ? directions[i] : _EdgeDirection.other;
      final paint = Paint()
        ..color = switch (dir) {
          _EdgeDirection.prereq => prereqColor.withValues(alpha: 0.75),
          _EdgeDirection.next => nextColor.withValues(alpha: 0.65),
          _EdgeDirection.related => relatedColor.withValues(alpha: 0.65),
          _EdgeDirection.other => otherColor,
        }
        ..strokeWidth = dir == _EdgeDirection.other ? 0.9 : 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawLine(center, targets[i], paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CloudEdgePainter oldDelegate) {
    if (oldDelegate.center != center ||
        oldDelegate.prereqColor != prereqColor ||
        oldDelegate.nextColor != nextColor ||
        oldDelegate.relatedColor != relatedColor ||
        oldDelegate.otherColor != otherColor ||
        oldDelegate.targets.length != targets.length ||
        oldDelegate.directions.length != directions.length) {
      return true;
    }
    for (int i = 0; i < targets.length; i++) {
      if (oldDelegate.targets[i] != targets[i]) return true;
    }
    for (int i = 0; i < directions.length; i++) {
      if (oldDelegate.directions[i] != directions[i]) return true;
    }
    return false;
  }
}
