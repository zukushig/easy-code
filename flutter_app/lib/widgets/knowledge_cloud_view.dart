import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/codetree_models.dart';
import '../theme/ink_weave_tokens.dart';
import 'grouped_card.dart';

/// 确定性径向知识云图（对齐 docs/09-VISUAL-DESIGN.md：中心节点 + 第一环 BFS 布局）。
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
    final neighborIds = <String>{
      for (final edge in edges) ...[
        if (edge.from == centerTopic.id) edge.to,
        if (edge.to == centerTopic.id) edge.from,
      ],
    };
    final connected = topics
        .where((t) => t.id != centerTopic.id && neighborIds.contains(t.id))
        .toList();
    final ringTopics = connected.isNotEmpty
        ? connected.take(6).toList()
        : topics.where((t) => t.id != centerTopic.id).take(6).toList();

    return GroupedCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('知识云图 · 径向预览', style: textTheme.titleSmall),
              Text(
                connected.isNotEmpty
                    ? '真实依赖 · ${connected.length} 条连线'
                    : '轻点节点切换中心',
                style: textTheme.labelSmall,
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
                                  2 * math.pi * i / math.max(1, ringTopics.length)),
                      cy +
                          radius *
                              math.sin(-math.pi / 2 +
                                  2 * math.pi * i / math.max(1, ringTopics.length)),
                    ),
                ];

                return Stack(
                  children: [
                    CustomPaint(
                      size: Size(w, h),
                      painter: _CloudEdgePainter(
                        center: Offset(cx, cy),
                        targets: positions,
                        edgeColor: scheme.outline.withValues(alpha: 0.5),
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
                                color: scheme.outline.withValues(alpha: 0.4),
                                width: InkWeaveTokens.separatorWidth,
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
        ],
      ),
    );
  }
}

class _CloudEdgePainter extends CustomPainter {
  const _CloudEdgePainter({
    required this.center,
    required this.targets,
    required this.edgeColor,
  });

  final Offset center;
  final List<Offset> targets;
  final Color edgeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = edgeColor
      ..strokeWidth = 1.25
      ..style = PaintingStyle.stroke;
    for (final target in targets) {
      canvas.drawLine(center, target, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CloudEdgePainter oldDelegate) =>
      oldDelegate.center != center ||
      oldDelegate.edgeColor != edgeColor ||
      oldDelegate.targets.length != targets.length;
}
