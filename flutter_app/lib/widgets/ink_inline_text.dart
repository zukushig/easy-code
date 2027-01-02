import 'package:material_ui/material_ui.dart';
import '../theme/ink_weave_tokens.dart';

/// 共享零依赖行内代码渲染器：
/// 将文本中的 `` `code` `` 片段渲染为暖纸底等宽胶囊，避免摘要/微课裸露原始反引号。
class InkInlineText extends StatelessWidget {
  const InkInlineText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  static final RegExp _inlineCodePattern = RegExp(r'`([^`]+)`|\*\*([^*]+)\*\*');

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final baseStyle = style ?? Theme.of(context).textTheme.bodyMedium;
    final matches = _inlineCodePattern.allMatches(text);
    if (matches.isEmpty) {
      return Text(
        text,
        style: baseStyle,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final m in matches) {
      if (m.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, m.start)));
      }
      final bold = m.group(2);
      if (bold != null) {
        spans.add(
          TextSpan(
            text: bold,
            style: baseStyle?.copyWith(fontWeight: FontWeight.w700),
          ),
        );
        cursor = m.end;
        continue;
      }
      final code = m.group(1) ?? '';
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Semantics(
            label: code,
            child: ExcludeSemantics(
              child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              code,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: (baseStyle?.fontSize ?? 14) * 0.88,
                height: 1.25,
                color: scheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ),
          ),
        ),
      );
      cursor = m.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return Text.rich(
      TextSpan(style: baseStyle, children: spans),
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
    );
  }
}

/// 静态标签令牌样式（非按钮，无按压态）。
class InkStaticTag extends StatelessWidget {
  const InkStaticTag({
    super.key,
    required this.label,
    this.color,
    this.textColor,
  });

  final String label;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color ?? scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(InkWeaveTokens.radiusTag),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 12,
              color: textColor ?? scheme.onSurfaceVariant,
            ),
      ),
    );
  }
}
