import 'dart:ui';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/ink_weave_tokens.dart';
import 'ink_motion.dart';

enum MainTab {
  learn('学习', Icons.menu_book_rounded, Icons.menu_book_rounded),
  dict('词典', Icons.translate_rounded, Icons.translate_rounded),
  terminal('终端', Icons.terminal_rounded, Icons.terminal_rounded),
  ai('AI', Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded),
  profile('我的', Icons.person_rounded, Icons.person_rounded);

  const MainTab(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// 底部悬浮半透明胶囊 Tab 栏：
/// - 共享弹簧滑动选中指示胶囊（可打断、保留速度）
/// - 顶部微弱镜面高光描边 + 毛玻璃材质（系统减弱透明度/动效时自动降级）
/// - 全量 Material Icons，无缺字框与滥用的星光符号
class FloatingTabBar extends StatefulWidget {
  const FloatingTabBar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    this.reduceMotion = false,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool reduceMotion;

  @override
  State<FloatingTabBar> createState() => _FloatingTabBarState();
}

class _FloatingTabBarState extends State<FloatingTabBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _indicatorCtrl;

  @override
  void initState() {
    super.initState();
    _indicatorCtrl = AnimationController.unbounded(
      vsync: this,
      value: widget.selectedIndex.toDouble(),
    );
  }

  @override
  void didUpdateWidget(covariant FloatingTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      final target = widget.selectedIndex.toDouble();
      final noMotion = widget.reduceMotion ||
          (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
      if (noMotion) {
        _indicatorCtrl.stop();
        _indicatorCtrl.value = target;
      } else {
        final velocity = _indicatorCtrl.velocity;
        _indicatorCtrl.animateWith(
          SpringSimulation(
            InkSprings.snappy,
            _indicatorCtrl.value,
            target,
            velocity,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _indicatorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final glassColor =
        isDark ? InkWeaveTokens.darkBarGlass : InkWeaveTokens.lightBarGlass;
    final effectiveReduceMotion = widget.reduceMotion ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final highContrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final tabCount = MainTab.values.length;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: InkWeaveTokens.floatingTabBarMargin,
          vertical: 12,
        ),
        child: Center(
          heightFactor: 1,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(InkWeaveTokens.radiusPill),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
                if (!isDark)
                  const BoxShadow(
                    color: InkWeaveTokens.lightCardShadow,
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(InkWeaveTokens.radiusPill),
              child: BackdropFilter(
                filter: highContrast
                    ? ImageFilter.blur(sigmaX: 0, sigmaY: 0)
                    : ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: CustomPaint(
                  foregroundPainter: _GlassRimPainter(
                    topColor: isDark
                        ? InkWeaveTokens.darkRimTop
                        : InkWeaveTokens.lightRimTop,
                    bottomColor: isDark
                        ? InkWeaveTokens.darkHairline
                        : InkWeaveTokens.lightHairline,
                  ),
                  child: Container(
                    height: InkWeaveTokens.floatingTabBarHeight,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                    decoration: BoxDecoration(
                      color: highContrast ? scheme.surface : glassColor,
                      borderRadius:
                          BorderRadius.circular(InkWeaveTokens.radiusPill),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final itemWidth = constraints.maxWidth / tabCount;
                        return Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            // 共享弹簧滑动选中胶囊
                            AnimatedBuilder(
                              animation: _indicatorCtrl,
                              builder: (context, _) {
                                final clampedPos = _indicatorCtrl.value
                                    .clamp(-0.08, tabCount - 0.92);
                                return Positioned(
                                  left: clampedPos * itemWidth,
                                  top: 0,
                                  bottom: 0,
                                  width: itemWidth,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? scheme.surfaceContainerHighest
                                          : scheme.surfaceContainerHighest
                                              .withValues(alpha: 0.92),
                                      borderRadius: BorderRadius.circular(
                                        InkWeaveTokens.radiusPill,
                                      ),
                                      border: Border.all(
                                        color: isDark
                                            ? InkWeaveTokens.darkRimTop
                                            : InkWeaveTokens.lightRimTop,
                                        width: InkWeaveTokens.separatorWidth,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            Row(
                              children: List.generate(tabCount, (index) {
                                final tab = MainTab.values[index];
                                final selected = index == widget.selectedIndex;
                                final tint = selected
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant;
                                void activate() {
                                  if (!selected) {
                                    HapticFeedback.selectionClick();
                                    widget.onSelect(index);
                                  }
                                }

                                return Expanded(
                                  child: Semantics(
                                    button: true,
                                    selected: selected,
                                    label: tab.label,
                                    excludeSemantics: true,
                                    onTap: activate,
                                    child: BouncyPressable(
                                      reduceMotion: effectiveReduceMotion,
                                      pressedScale: 0.93,
                                      onTap: activate,
                                      child: Container(
                                        constraints: const BoxConstraints(
                                          minHeight: InkWeaveTokens.minTouch,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        alignment: Alignment.center,
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            AnimatedScale(
                                              scale: selected ? 1.06 : 1.0,
                                              duration: effectiveReduceMotion
                                                  ? InkWeaveTokens
                                                      .reducedDuration
                                                  : InkWeaveTokens
                                                      .microDuration,
                                              curve: Curves.easeOutCubic,
                                              child: Icon(
                                                selected
                                                    ? tab.selectedIcon
                                                    : tab.icon,
                                                size: 20,
                                                color: tint,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                tab.label,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: selected
                                                      ? FontWeight.w600
                                                      : FontWeight.w400,
                                                  color: tint,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassRimPainter extends CustomPainter {
  const _GlassRimPainter({
    required this.topColor,
    required this.bottomColor,
  });

  final Color topColor;
  final Color bottomColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = InkWeaveTokens.separatorWidth;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(stroke / 2),
      Radius.circular(size.height / 2),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [topColor, bottomColor],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _GlassRimPainter oldDelegate) {
    return oldDelegate.topColor != topColor ||
        oldDelegate.bottomColor != bottomColor;
  }
}
