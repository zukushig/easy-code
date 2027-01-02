import 'package:material_ui/material_ui.dart';
import 'ink_motion.dart';
import '../theme/ink_weave_tokens.dart';

/// 经典 iOS 17/18 圆角分组卡片（24dp 圆角 + 0.5dp 顶部高光描边 + 浅色轻柔环境阴影）。
/// 深色 OLED 下使用顶亮底暗的渐变细描边模拟自上而下的物理微光，零 Shader 开销。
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
    this.elevated = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final double? borderWidth;
  final BorderRadius? borderRadius;
  final Color? color;
  final VoidCallback? onTap;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final effectiveRadius =
        borderRadius ?? BorderRadius.circular(InkWeaveTokens.radiusLarge);
    final strokeWidth = borderWidth ?? (isDark ? InkWeaveTokens.separatorWidth : 0.75);
    final useRimGradient = borderColor == null && isDark;
    final content =
        padding != null ? Padding(padding: padding!, child: child) : child;

    Widget card = Material(
      color: color ?? scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: effectiveRadius,
        side: useRimGradient
            ? BorderSide.none
            : BorderSide(
                color: borderColor ?? scheme.outlineVariant,
                width: strokeWidth,
              ),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );

    if (useRimGradient) {
      card = CustomPaint(
        foregroundPainter: _TopRimBorderPainter(
          borderRadius: effectiveRadius,
          strokeWidth: strokeWidth,
          topColor: InkWeaveTokens.darkRimTop,
          bottomColor: InkWeaveTokens.darkRimBottom,
        ),
        child: card,
      );
    }

    if (!isDark && elevated && color == null) {
      card = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: effectiveRadius,
          boxShadow: const [
            BoxShadow(
              color: InkWeaveTokens.lightCardShadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: card,
      );
    }

    return onTap != null ? BouncyPressable(onTap: onTap, child: card) : card;
  }
}

class _TopRimBorderPainter extends CustomPainter {
  const _TopRimBorderPainter({
    required this.borderRadius,
    required this.strokeWidth,
    required this.topColor,
    required this.bottomColor,
  });

  final BorderRadius borderRadius;
  final double strokeWidth;
  final Color topColor;
  final Color bottomColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inset = strokeWidth / 2;
    final rrect = borderRadius.toRRect(rect).deflate(inset);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [topColor, bottomColor],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _TopRimBorderPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.topColor != topColor ||
        oldDelegate.bottomColor != bottomColor;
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
