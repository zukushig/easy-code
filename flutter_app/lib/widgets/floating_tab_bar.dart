import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/ink_weave_tokens.dart';

enum MainTab {
  learn('学习', CupertinoIcons.book),
  dict('词典', CupertinoIcons.book_solid),
  terminal('终端', CupertinoIcons.chevron_left_slash_chevron_right),
  ai('AI', CupertinoIcons.sparkles),
  profile('我的', CupertinoIcons.person);

  const MainTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// 底部悬浮半透明胶囊 Tab 栏（BackdropFilter 毛玻璃 + 0.5dp 细描边 + 柔和阴影）。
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
    final duration = reduceMotion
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
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(MainTab.values.length, (index) {
                      final tab = MainTab.values[index];
                      final selected = index == selectedIndex;
                      final tint = selected
                          ? scheme.onSurface
                          : scheme.onSurfaceVariant;

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (!selected) {
                            HapticFeedback.selectionClick();
                            onSelect(index);
                          }
                        },
                        child: AnimatedContainer(
                          duration: duration,
                          curve: Curves.easeOutCubic,
                          constraints: const BoxConstraints(
                            minWidth: 64,
                            minHeight: InkWeaveTokens.minTouch,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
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
                              Icon(tab.icon, size: 20, color: tint),
                              const SizedBox(height: 2),
                              Text(
                                tab.label,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: tint,
                                ),
                              ),
                            ],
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
