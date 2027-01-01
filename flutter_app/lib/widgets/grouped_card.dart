import 'package:material_ui/material_ui.dart';
import 'ink_motion.dart';
import '../theme/ink_weave_tokens.dart';

/// 经典 iOS 17/18 圆角分组卡片（24dp 圆角 + 0.5dp 细描边 + 纯色表面）。
class GroupedCard extends StatelessWidget {
  const GroupedCard({
    super.key,
    required this.child,
    this.padding,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.color,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final double? borderWidth;
  final BorderRadius? borderRadius;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final effectiveRadius =
        borderRadius ?? BorderRadius.circular(InkWeaveTokens.radiusLarge);
    final content =
        padding != null ? Padding(padding: padding!, child: child) : child;

    final card = Material(
      color: color ?? scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: effectiveRadius,
        side: BorderSide(
          color: borderColor ?? scheme.outline.withValues(alpha: 0.45),
          width: borderWidth ?? InkWeaveTokens.separatorWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
    return onTap != null ? BouncyPressable(onTap: onTap, child: card) : card;
  }
}

/// 分组列表内部 0.5dp 细分隔线，默认左侧内缩 16dp。
class GroupedSeparator extends StatelessWidget {
  const GroupedSeparator({super.key, this.indent = 16.0});

  final double indent;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: InkWeaveTokens.separatorWidth,
      thickness: InkWeaveTokens.separatorWidth,
      indent: indent,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}
