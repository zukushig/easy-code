import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/ink_weave_tokens.dart';

/// iOS 风格橡皮筋回弹滚动物理，保证不足一屏时仍可顺滑下拉回弹。
const ScrollPhysics inkBounceScrollPhysics = BouncingScrollPhysics(
  parent: AlwaysScrollableScrollPhysics(),
);

/// 统一弹簧物理令牌，对齐 docs/09-VISUAL-DESIGN.md §7（snappy / standard / bouncy / sheet）。
class InkSprings {
  const InkSprings._();

  static const SpringDescription snappy = SpringDescription(
    mass: 1.0,
    stiffness: 500.0,
    damping: 44.0,
  );
  static const SpringDescription standard = SpringDescription(
    mass: 1.0,
    stiffness: 250.0,
    damping: 32.0,
  );
  static const SpringDescription bouncy = SpringDescription(
    mass: 1.0,
    stiffness: 220.0,
    damping: 21.0,
  );
  static const SpringDescription sheet = SpringDescription(
    mass: 1.0,
    stiffness: 440.0,
    damping: 34.0,
  );
}

/// 可打断的按压回弹容器：基于显式 AnimationController + SpringSimulation。
/// 快速连点、滑动取消或中途松手都会从当前缩放值平滑反向回弹，不会生硬跳变。
class BouncyPressable extends StatefulWidget {
  const BouncyPressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.reduceMotion = false,
    this.behavior = HitTestBehavior.opaque,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool reduceMotion;
  final HitTestBehavior behavior;

  @override
  State<BouncyPressable> createState() => _BouncyPressableState();
}

class _BouncyPressableState extends State<BouncyPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const _spring = SpringDescription(
    mass: 1.0,
    stiffness: 460.0,
    damping: 24.0,
  );

  bool get _shouldReduce =>
      widget.reduceMotion || (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      value: 1.0,
      lowerBound: 0.85,
      upperBound: 1.08,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _pressDown() {
    if (widget.onTap == null) return;
    if (_shouldReduce) {
      _controller.value = widget.pressedScale;
      return;
    }
    _controller.stop();
    _controller.animateTo(
      widget.pressedScale,
      duration: const Duration(milliseconds: 95),
      curve: Curves.easeOutCubic,
    );
  }

  void _springBack() {
    if (_shouldReduce) {
      _controller.value = 1.0;
      return;
    }
    _controller.stop();
    final simulation = SpringSimulation(_spring, _controller.value, 1.0, 0.0);
    _controller.animateWith(simulation);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: (_) => _pressDown(),
      onTapUp: (_) => _springBack(),
      onTapCancel: _springBack,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          scale: _controller.value,
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// 弹簧滑入 + 淡入淡出页面过渡路由（支持手势/返回中断与减弱动效）。
class InkSpringPageRoute<T> extends PageRouteBuilder<T> {
  InkSpringPageRoute({
    required WidgetBuilder builder,
    bool reduceMotion = false,
  }) : super(
          transitionDuration: reduceMotion
              ? InkWeaveTokens.reducedDuration
              : const Duration(milliseconds: 340),
          reverseTransitionDuration: reduceMotion
              ? InkWeaveTokens.reducedDuration
              : const Duration(milliseconds: 260),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final noMotion = reduceMotion ||
                (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
            if (noMotion) return child;
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.06, 0.0),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}

/// 黑白单色呼吸骨架加载卡片（替代静态转圈，契合 Apple HIG v3 视觉）。
class InkShimmerList extends StatefulWidget {
  const InkShimmerList({
    super.key,
    this.itemCount = 4,
    this.reduceMotion = false,
  });

  final int itemCount;
  final bool reduceMotion;

  @override
  State<InkShimmerList> createState() => _InkShimmerListState();
}

class _InkShimmerListState extends State<InkShimmerList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final noMotion = widget.reduceMotion ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

    if (noMotion && _controller.isAnimating) {
      _controller.stop();
    } else if (!noMotion && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha = noMotion ? 0.55 : (0.35 + _controller.value * 0.45);
        final barColor = scheme.surfaceContainerHighest.withValues(alpha: alpha);
        return Column(
          children: List.generate(
            widget.itemCount,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(InkWeaveTokens.radiusLarge),
                  border: Border.all(
                    color: scheme.outline.withValues(alpha: 0.35),
                    width: InkWeaveTokens.separatorWidth,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: index.isEven ? 180 : 140,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 10,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 10,
                      width: 210,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 克制的黑白单色呼吸状态条，替代默认转圈动画，用于 AI 流式等待与轻任务加载。
class InkBreathingStatus extends StatefulWidget {
  const InkBreathingStatus({
    super.key,
    required this.label,
    this.reduceMotion = false,
  });

  final String label;
  final bool reduceMotion;

  @override
  State<InkBreathingStatus> createState() => _InkBreathingStatusState();
}

class _InkBreathingStatusState extends State<InkBreathingStatus>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final noMotion = widget.reduceMotion ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (noMotion && _controller.isAnimating) {
      _controller.stop();
    } else if (!noMotion && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }

    return Semantics(
      liveRegion: true,
      label: widget.label,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Opacity(
                    opacity: noMotion
                        ? 0.55
                        : (0.28 +
                            0.67 *
                                ((_controller.value + i * 0.25) % 1.0)
                                    .clamp(0.0, 1.0)),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: scheme.onSurface,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
