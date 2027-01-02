import 'dart:math' as math;
import 'dart:ui' show PathMetric;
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

/// 确定性径向知识云图（v2.8.7 水墨流韵动效版）：
/// 中心 + 第一环 6 + 第二环 12（共 19 节点）+ `+N` 聚合提示。
/// - 节点间采用二阶贝塞尔弧线 + 淡墨晕层，告别生硬直线；
/// - 切换中心节点时，曲线笔触生长展开，周边节点平滑位移；
/// - 前置/后续路径附带轻柔流向墨点，自动尊重系统「减少动态效果」设置。
class KnowledgeCloudView extends StatefulWidget {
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
  State<KnowledgeCloudView> createState() => _KnowledgeCloudViewState();
}

class _KnowledgeCloudViewState extends State<KnowledgeCloudView>
    with TickerProviderStateMixin {
  static const double _centerWidth = 118.0;
  static const double _centerHeight = 48.0;

  late final AnimationController _ambientController;
  late final AnimationController _transitionController;
  late final Animation<double> _transitionCurve;
  late final Listenable _painterListenable;
  bool _reduceMotion = false;
  bool _ambientActive = false;

  void _triggerAmbientPulse({bool restart = false}) {
    if (_reduceMotion || !TickerMode.valuesOf(context).enabled) {
      _ambientController.stop();
      _ambientController.value = 0.0;
      _ambientActive = false;
      return;
    }
    _ambientActive = true;
    if (restart) {
      _ambientController.forward(from: 0.0);
    } else if (!_ambientController.isAnimating &&
        _ambientController.value < 1.0) {
      _ambientController.forward();
    }
  }

  @override
  void initState() {
    super.initState();
    // 有限周期呼吸（单次 2 轮水波后自然静落），避免常驻 60fps 耗电与测试 pumpAndSettle 超时
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _ambientActive = false);
        }
      });
    _transitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: 1.0,
    );
    _transitionCurve = CurvedAnimation(
      parent: _transitionController,
      curve: Curves.easeOutCubic,
    );
    _painterListenable =
        Listenable.merge([_ambientController, _transitionCurve]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    if (_reduceMotion || !tickerEnabled) {
      _ambientController.stop();
      _ambientController.value = 0.0;
      _transitionController.value = 1.0;
      _ambientActive = false;
    } else if (!_ambientActive && _ambientController.value == 0.0) {
      _triggerAmbientPulse(restart: true);
    }
  }

  @override
  void didUpdateWidget(covariant KnowledgeCloudView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusedId != widget.focusedId) {
      if (_reduceMotion || !TickerMode.valuesOf(context).enabled) {
        _transitionController.value = 1.0;
      } else {
        _transitionController.forward(from: 0.0);
        _triggerAmbientPulse(restart: true);
      }
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    _transitionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topics = widget.topics;
    if (topics.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final centerTopic = topics.firstWhere(
      (t) => t.id == widget.focusedId,
      orElse: () => topics.first,
    );

    final prereqIds = <String>{};
    final nextIds = <String>{};
    final relatedIds = <String>{};
    for (final edge in widget.edges) {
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
    final innerRing = ordered.take(KnowledgeCloudView.maxInnerRing).toList();
    final outerRing = ordered
        .skip(innerRing.length)
        .take(KnowledgeCloudView.maxOuterRing)
        .toList();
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
    final otherColor = scheme.outline.withValues(alpha: 0.36);
    final hasAnyConnection = connected.isNotEmpty;
    final headerSummary = hasAnyConnection
        ? [
            '前置 ${prereqTopics.length}',
            '后续 ${nextTopics.length}',
            if (relatedTopics.isNotEmpty) '关联 ${relatedTopics.length}（非前置）',
          ].join(' · ')
        : '轻点节点切换中心';

    final canvasHeight = outerRing.isEmpty ? 236.0 : 312.0;
    final animDuration =
        _reduceMotion ? Duration.zero : const Duration(milliseconds: 380);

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
                    ? math.min(w, h) * 0.35
                    : math.min(w, h) * 0.255;
                final outerRadius = math.min(w, h) * 0.445;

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
                  clipBehavior: Clip.none,
                  children: [
                    // 弧线墨迹连线 + 流向墨点 + 中心水波晕环
                    RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _painterListenable,
                        builder: (context, _) {
                          final phase = (_reduceMotion || !_ambientActive)
                              ? -1.0
                              : (_ambientController.value * 2.0) % 1.0;
                          return CustomPaint(
                            size: Size(w, h),
                            painter: _CloudEdgePainter(
                              center: Offset(cx, cy),
                              targets: [...innerPositions, ...outerPositions],
                              directions: [
                                ...innerDirections,
                                ...outerDirections,
                              ],
                              prereqColor: prereqColor,
                              nextColor: nextColor,
                              relatedColor: relatedColor,
                              otherColor: otherColor,
                              revealProgress: _transitionCurve.value,
                              flowPhase: phase,
                              haloColor: scheme.primary,
                            ),
                          );
                        },
                      ),
                    ),
                    // 第二环节点（最多 12 个）
                    for (int i = 0; i < outerRing.length; i++)
                      _buildRingNode(
                        topic: outerRing[i],
                        position: outerPositions[i],
                        direction: outerDirections[i],
                        width: 78,
                        height: 30,
                        fontSize: 10,
                        animDuration: animDuration,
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
                        width: 96,
                        height: 38,
                        fontSize: 11,
                        animDuration: animDuration,
                        scheme: scheme,
                        prereqColor: prereqColor,
                        nextColor: nextColor,
                        relatedColor: relatedColor,
                        dueColor: dueColor,
                        masteredTint: masteredTint,
                      ),
                    // 中心聚焦节点（精确居中 + 切换平滑缩放过渡）
                    Positioned(
                      left: cx - _centerWidth / 2,
                      top: cy - _centerHeight / 2,
                      child: AnimatedSwitcher(
                        duration: animDuration,
                        transitionBuilder: (child, animation) {
                          final curved = CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          );
                          return FadeTransition(
                            opacity: curved,
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 0.90, end: 1.0)
                                  .animate(curved),
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          key: ValueKey('center-${centerTopic.id}'),
                          width: _centerWidth,
                          height: _centerHeight,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(
                              InkWeaveTokens.radiusPill,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: scheme.primary.withValues(alpha: 0.22),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Tooltip(
                            message: centerTopic.titleZh,
                            child: Text(
                              centerTopic.titleZh,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                              fontSize: 11,
                              height: 1.25,
                              fontWeight: FontWeight.w600,
                              color: scheme.onPrimary,
                            ),
                          ),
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
                        Text(
                          '前置 · ${t.titleZh}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall,
                        ),
                    side: BorderSide(color: prereqColor.withValues(alpha: 0.6)),
                    shape: const StadiumBorder(),
                    onPressed: () => widget.onSelectTopic(t.id),
                  ),
                for (final t in nextTopics.take(3))
                  ActionChip(
                    label:
                        Text(
                          '后续 · ${t.titleZh}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall,
                        ),
                    side: BorderSide(color: nextColor.withValues(alpha: 0.5)),
                    shape: const StadiumBorder(),
                    onPressed: () => widget.onSelectTopic(t.id),
                  ),
                for (final t in relatedTopics.take(3))
                  ActionChip(
                    label:
                        Text(
                          '关联 · ${t.titleZh}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall,
                        ),
                    side:
                        BorderSide(color: relatedColor.withValues(alpha: 0.6)),
                    shape: const StadiumBorder(),
                    onPressed: () => widget.onSelectTopic(t.id),
                  ),
              ],
            ),
          ],
          if (widget.onOpenLesson != null ||
              widget.onSearchTerms != null ||
              widget.onAskAi != null) ...[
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
                  if (widget.onOpenLesson != null)
                    ActionChip(
                      label: const Text('进入微课'),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => widget.onOpenLesson!(centerTopic),
                    ),
                  if (widget.onSearchTerms != null)
                    ActionChip(
                      label: const Text('查关联词'),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => widget.onSearchTerms!(centerTopic),
                    ),
                  if (widget.onAskAi != null)
                    ActionChip(
                      label: const Text('问 AI'),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => widget.onAskAi!(centerTopic),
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
    required Duration animDuration,
    required ColorScheme scheme,
    required Color prereqColor,
    required Color nextColor,
    required Color relatedColor,
    required Color dueColor,
    required Color masteredTint,
  }) {
    final isMastered = widget.masteredIds.contains(topic.id);
    final isDue = widget.dueIds.contains(topic.id);
    final borderColor = isDue
        ? dueColor.withValues(alpha: 0.85)
        : switch (direction) {
            _EdgeDirection.prereq => prereqColor.withValues(alpha: 0.72),
            _EdgeDirection.next => nextColor.withValues(alpha: 0.56),
            _EdgeDirection.related => relatedColor.withValues(alpha: 0.68),
            _EdgeDirection.other => scheme.outline.withValues(alpha: 0.35),
          };
    return AnimatedPositioned(
      key: ValueKey('node-${topic.id}'),
      duration: animDuration,
      curve: Curves.easeOutCubic,
      left: position.dx - width / 2,
      top: position.dy - height / 2,
      child: Semantics(
        button: true,
        label: switch (direction) {
          _EdgeDirection.prereq => '前置节点，${topic.titleZh}',
          _EdgeDirection.next => '后续节点，${topic.titleZh}',
          _EdgeDirection.related => '关联节点，${topic.titleZh}',
          _EdgeDirection.other => '节点，${topic.titleZh}',
        },
        child: GestureDetector(
          onTap: () => widget.onSelectTopic(topic.id),
          child: AnimatedContainer(
          duration: animDuration,
          curve: Curves.easeOutCubic,
          width: width,
          height: height,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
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
    required this.revealProgress,
    required this.flowPhase,
    required this.haloColor,
  });

  final Offset center;
  final List<Offset> targets;
  final List<_EdgeDirection> directions;
  final Color prereqColor;
  final Color nextColor;
  final Color relatedColor;
  final Color otherColor;
  final double revealProgress;
  final double flowPhase; // -1 表示减少动态效果，关闭流向墨点与呼吸光环
  final Color haloColor;

  Path _buildCurvedEdge(Offset from, Offset to, int index) {
    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist < 1e-3) {
      return Path()
        ..moveTo(from.dx, from.dy)
        ..lineTo(to.dx, to.dy);
    }
    // 垂直法线方向施加轻微交错弧度，模拟自然水墨枝脉弯曲
    final nx = -dy / dist;
    final ny = dx / dist;
    final sign = index.isEven ? 1.0 : -1.0;
    final bend = (dist * 0.22).clamp(14.0, 32.0) * sign;
    final mid = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2);
    final ctrl = Offset(mid.dx + nx * bend, mid.dy + ny * bend);
    return Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, to.dx, to.dy);
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      const double dashLen = 4.5;
      const double gapLen = 4.0;
      while (distance < metric.length) {
        final next = math.min(distance + dashLen, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLen + gapLen;
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 中心轻柔呼吸墨晕环（如水墨落纸扩散）
    if (flowPhase >= 0.0) {
      final haloT = flowPhase;
      final haloRadius = 30.0 + haloT * 28.0;
      final haloAlpha = (1.0 - haloT) * 0.18;
      canvas.drawCircle(
        center,
        haloRadius,
        Paint()
          ..color = haloColor.withValues(alpha: haloAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    final clampedReveal = revealProgress.clamp(0.0, 1.0);
    for (int i = 0; i < targets.length; i++) {
      final dir = i < directions.length ? directions[i] : _EdgeDirection.other;
      final baseColor = switch (dir) {
        _EdgeDirection.prereq => prereqColor,
        _EdgeDirection.next => nextColor,
        _EdgeDirection.related => relatedColor,
        _EdgeDirection.other => otherColor,
      };
      final target = targets[i];
      final fullPath = _buildCurvedEdge(center, target, i);
      final metrics = fullPath.computeMetrics().toList();
      if (metrics.isEmpty) continue;
      final metric = metrics.first;
      final visiblePath =
          metric.extractPath(0.0, metric.length * clampedReveal);

      // 淡墨晕染底层
      if (dir != _EdgeDirection.other) {
        canvas.drawPath(
          visiblePath,
          Paint()
            ..color = baseColor.withValues(alpha: 0.13)
            ..strokeWidth = 4.2
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke,
        );
      }

      final corePaint = Paint()
        ..color = switch (dir) {
          _EdgeDirection.prereq => prereqColor.withValues(alpha: 0.72),
          _EdgeDirection.next => nextColor.withValues(alpha: 0.62),
          _EdgeDirection.related => relatedColor.withValues(alpha: 0.58),
          _EdgeDirection.other => otherColor,
        }
        ..strokeWidth = dir == _EdgeDirection.other ? 0.9 : 1.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      if (dir == _EdgeDirection.related || dir == _EdgeDirection.other) {
        _drawDashedPath(canvas, visiblePath, corePaint);
      } else {
        canvas.drawPath(visiblePath, corePaint);
      }

      // 前置（外→中）与后续（中→外）流向墨点
      if (flowPhase >= 0.0 &&
          clampedReveal >= 0.92 &&
          (dir == _EdgeDirection.prereq || dir == _EdgeDirection.next)) {
        final phase = (flowPhase + i * 0.21) % 1.0;
        final t = dir == _EdgeDirection.prereq ? (1.0 - phase) : phase;
        final tangent = metric.getTangentForOffset(metric.length * t);
        if (tangent != null) {
          final edgeFade = math.sin(phase * math.pi).clamp(0.0, 1.0);
          canvas.drawCircle(
            tangent.position,
            2.6,
            Paint()
              ..color = baseColor.withValues(alpha: 0.85 * edgeFade)
              ..style = PaintingStyle.fill,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CloudEdgePainter oldDelegate) {
    if (oldDelegate.center != center ||
        oldDelegate.revealProgress != revealProgress ||
        oldDelegate.flowPhase != flowPhase ||
        oldDelegate.haloColor != haloColor ||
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
