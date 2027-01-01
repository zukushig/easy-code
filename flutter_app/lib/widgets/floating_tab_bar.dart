import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/ink_weave_tokens.dart';
import 'ink_motion.dart';

enum MainTab {
  learn('学习', Icons.menu_book_rounded),
  dict('词典', Icons.translate_rounded),
  terminal('终端', Icons.terminal_rounded),
  ai('AI', Icons.auto_awesome_rounded),
  profile('我的', Icons.person_rounded);

  const MainTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// 底部悬浮半透明胶囊 Tab 栏（Material 图标修复缺字框 + 可打断按压回弹）。
class FloatingTabBar extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final glassColor =
        isDark ? InkWeaveTokens.darkBarGlass : InkWeaveTokens.lightBarGlass;
    final effectiveReduceMotion =
        reduceMotion || (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final duration = effectiveReduceMotion
        ? InkWeaveTokens.reducedDuration
        : InkWeaveTokens.snappyDuration;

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
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(InkWeaveTokens.radiusPill),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  height: InkWeaveTokens.floatingTabBarHeight,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: glassColor,
                    borderRadius:
                        BorderRadius.circular(InkWeaveTokens.radiusPill),
                    border: Border.all(
                      color: isDark
                          ? InkWeaveTokens.darkHairline
                          : InkWeaveTokens.lightHairline,
                      width: InkWeaveTokens.separatorWidth,
                    ),
                  ),
                  child: Row(
                    children: List.generate(MainTab.values.length, (index) {
                      final tab = MainTab.values[index];
                      final selected = index == selectedIndex;
                      final tint =
                          selected ? scheme.onSurface : scheme.onSurfaceVariant;
                      void activate() {
                        if (!selected) {
                          HapticFeedback.selectionClick();
                          onSelect(index);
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
                            pressedScale: 0.92,
                            onTap: activate,
                            child: AnimatedContainer(
                              duration: duration,
                              curve: Curves.easeOutBack,
                              constraints: const BoxConstraints(
                                minHeight: InkWeaveTokens.minTouch,
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: selected
                                    ? scheme.surfaceContainerHighest
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(
                                  InkWeaveTokens.radiusPill,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AnimatedScale(
                                    scale: selected ? 1.08 : 1.0,
                                    duration: duration,
                                    curve: Curves.easeOutBack,
                                    child: Icon(tab.icon, size: 20, color: tint),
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
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
