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

/// 确定性径向知识云图（借鉴 roadmap.sh：高亮前置依赖、后续进阶与关联节点）。
class KnowledgeCloudView extends StatelessWidget {
  const KnowledgeCloudView({
    super.key,
    required this.topics,
    required this.focusedId,
    required this.onSelectTopic,
    this.edges = const [],
  });

  final List<TopicItem> topics;
  final String? focusedId;
  final ValueChanged<String> onSelectTopic;
  final List<PackEdge> edges;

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
    // 同一节点同时存在多种关系时，前置/后续优先于关联展示。
    relatedIds.removeAll(prereqIds);
    relatedIds.removeAll(nextIds);
    final neighborIds = <String>{...prereqIds, ...nextIds, ...relatedIds};

    final prereqTopics = topics.where((t) => prereqIds.contains(t.id)).toList();
    final nextTopics = topics.where((t) => nextIds.contains(t.id)).toList();
    final relatedTopics =
        topics.where((t) => relatedIds.contains(t.id)).toList();
    final connected = topics
        .where((t) => t.id != centerTopic.id && neighborIds.contains(t.id))
        .toList();
    final ringTopics = connected.isNotEmpty
        ? connected.take(6).toList()
        : topics.where((t) => t.id != centerTopic.id).take(6).toList();

    final directions = <_EdgeDirection>[
      for (final t in ringTopics)
        if (nextIds.contains(t.id))
          _EdgeDirection.next
        else if (prereqIds.contains(t.id))
          _EdgeDirection.prereq
        else if (relatedIds.contains(t.id))
          _EdgeDirection.related
        else
          _EdgeDirection.other,
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final prereqColor =
        isDark ? const Color(0xFF64D2FF) : const Color(0xFF0A84FF);
    final nextColor = scheme.primary;
    final relatedColor =
        isDark ? const Color(0xFFFFD60A) : const Color(0xFFB25000);
    final otherColor = scheme.outline.withValues(alpha: 0.45);
    final hasAnyConnection = connected.isNotEmpty;
    final headerSummary = hasAnyConnection
        ? [
            '前置 ${prereqTopics.length}',
            '后续 ${nextTopics.length}',
            if (relatedTopics.isNotEmpty) '关联 ${relatedTopics.length}',
          ].join(' · ')
        : '轻点节点切换中心';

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
            height: 220,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                final cx = w / 2;
                final cy = h / 2;
                final radius = math.min(w, h) * 0.34;

                final positions = <Offset>[
                  for (int i = 0; i < ringTopics.length; i++)
                    Offset(
                      cx +
                          radius *
                              math.cos(-math.pi / 2 +
                                  2 *
                                      math.pi *
                                      i /
                                      math.max(1, ringTopics.length)),
                      cy +
                          radius *
                              math.sin(-math.pi / 2 +
                                  2 *
                                      math.pi *
                                      i /
                                      math.max(1, ringTopics.length)),
                    ),
                ];

                return Stack(
                  children: [
                    RepaintBoundary(
                      child: CustomPaint(
                        size: Size(w, h),
                        painter: _CloudEdgePainter(
                          center: Offset(cx, cy),
                          targets: positions,
                          directions: directions,
                          prereqColor: prereqColor,
                          nextColor: nextColor,
                          relatedColor: relatedColor,
                          otherColor: otherColor,
                        ),
                      ),
                    ),
                    // 外环节点
                    for (int i = 0; i < ringTopics.length; i++)
                      Positioned(
                        left: positions[i].dx - 44,
                        top: positions[i].dy - 22,
                        child: GestureDetector(
                          onTap: () => onSelectTopic(ringTopics[i].id),
                          child: Container(
                            width: 88,
                            height: 44,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(
                                InkWeaveTokens.radiusPill,
                              ),
                              border: Border.all(
                                color: switch (directions[i]) {
                                  _EdgeDirection.prereq =>
                                    prereqColor.withValues(alpha: 0.7),
                                  _EdgeDirection.next =>
                                    nextColor.withValues(alpha: 0.55),
                                  _EdgeDirection.related =>
                                    relatedColor.withValues(alpha: 0.7),
                                  _EdgeDirection.other =>
                                    scheme.outline.withValues(alpha: 0.35),
                                },
                                width: directions[i] == _EdgeDirection.other
                                    ? InkWeaveTokens.separatorWidth
                                    : 1.2,
                              ),
                            ),
                            child: Text(
                              ringTopics[i].titleZh,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    // 中心聚焦节点
                    Positioned(
                      left: cx - 54,
                      top: cy - 26,
                      child: Container(
                        width: 108,
                        height: 52,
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
        ],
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
        ..strokeWidth = dir == _EdgeDirection.other ? 1.1 : 1.75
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
