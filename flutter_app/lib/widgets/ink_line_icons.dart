import 'package:material_ui/material_ui.dart';

enum InkLineGlyph { learn, dict, terminal, ai, profile }

/// 统一 `1.5px` 墨线矢量图标（零外部 SVG / 字体依赖），用于底栏与品牌导航位。
class InkLineIcon extends StatelessWidget {
  const InkLineIcon(
    this.glyph, {
    super.key,
    required this.color,
    this.size = 20,
    this.strokeWidth = 1.5,
  });

  final InkLineGlyph glyph;
  final Color color;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _InkLinePainter(
        glyph: glyph,
        color: color,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _InkLinePainter extends CustomPainter {
  const _InkLinePainter({
    required this.glyph,
    required this.color,
    required this.strokeWidth,
  });

  final InkLineGlyph glyph;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (glyph) {
      case InkLineGlyph.learn:
        // 摊开的书页（宣纸册）
        final left = Path()
          ..moveTo(12 * s, 6 * s)
          ..quadraticBezierTo(8 * s, 4.5 * s, 3 * s, 5.5 * s)
          ..lineTo(3 * s, 18.5 * s)
          ..quadraticBezierTo(8 * s, 17.5 * s, 12 * s, 19.5 * s);
        final right = Path()
          ..moveTo(12 * s, 6 * s)
          ..quadraticBezierTo(16 * s, 4.5 * s, 21 * s, 5.5 * s)
          ..lineTo(21 * s, 18.5 * s)
          ..quadraticBezierTo(16 * s, 17.5 * s, 12 * s, 19.5 * s);
        canvas.drawPath(left, paint);
        canvas.drawPath(right, paint);
        canvas.drawLine(
          Offset(12 * s, 6 * s),
          Offset(12 * s, 19.5 * s),
          paint,
        );
        break;

      case InkLineGlyph.dict:
        // 简约词典签页
        final book = RRect.fromRectAndRadius(
          Rect.fromLTWH(4.5 * s, 3.5 * s, 15 * s, 17 * s),
          Radius.circular(2.5 * s),
        );
        canvas.drawRRect(book, paint);
        canvas.drawLine(Offset(8.5 * s, 9 * s), Offset(15.5 * s, 9 * s), paint);
        canvas.drawLine(
          Offset(8.5 * s, 13 * s),
          Offset(14 * s, 13 * s),
          paint,
        );
        canvas.drawLine(
          Offset(12 * s, 13 * s),
          Offset(12 * s, 16.5 * s),
          paint,
        );
        break;

      case InkLineGlyph.terminal:
        // 终端方框 + >_
        final box = RRect.fromRectAndRadius(
          Rect.fromLTWH(3.5 * s, 4.5 * s, 17 * s, 15 * s),
          Radius.circular(2.8 * s),
        );
        canvas.drawRRect(box, paint);
        final chevron = Path()
          ..moveTo(7.5 * s, 9.5 * s)
          ..lineTo(10.8 * s, 12 * s)
          ..lineTo(7.5 * s, 14.5 * s);
        canvas.drawPath(chevron, paint);
        canvas.drawLine(
          Offset(12.5 * s, 14.5 * s),
          Offset(16.2 * s, 14.5 * s),
          paint,
        );
        break;

      case InkLineGlyph.ai:
        // 克制的墨线对话气泡 + 三点
        final bubble = Path()
          ..moveTo(5.5 * s, 5 * s)
          ..lineTo(18.5 * s, 5 * s)
          ..quadraticBezierTo(20.5 * s, 5 * s, 20.5 * s, 7 * s)
          ..lineTo(20.5 * s, 14.5 * s)
          ..quadraticBezierTo(20.5 * s, 16.5 * s, 18.5 * s, 16.5 * s)
          ..lineTo(10 * s, 16.5 * s)
          ..lineTo(6 * s, 20 * s)
          ..lineTo(6.8 * s, 16.5 * s)
          ..lineTo(5.5 * s, 16.5 * s)
          ..quadraticBezierTo(3.5 * s, 16.5 * s, 3.5 * s, 14.5 * s)
          ..lineTo(3.5 * s, 7 * s)
          ..quadraticBezierTo(3.5 * s, 5 * s, 5.5 * s, 5 * s)
          ..close();
        canvas.drawPath(bubble, paint);
        final dotPaint = Paint()
          ..color = color
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(8.8 * s, 10.8 * s), 1.0 * s, dotPaint);
        canvas.drawCircle(Offset(12 * s, 10.8 * s), 1.0 * s, dotPaint);
        canvas.drawCircle(Offset(15.2 * s, 10.8 * s), 1.0 * s, dotPaint);
        break;

      case InkLineGlyph.profile:
        // 简约人物轮廓
        canvas.drawCircle(Offset(12 * s, 8.2 * s), 3.3 * s, paint);
        final shoulders = Path()
          ..moveTo(5 * s, 19.2 * s)
          ..quadraticBezierTo(5.8 * s, 13.8 * s, 12 * s, 13.8 * s)
          ..quadraticBezierTo(18.2 * s, 13.8 * s, 19 * s, 19.2 * s);
        canvas.drawPath(shoulders, paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _InkLinePainter oldDelegate) {
    return oldDelegate.glyph != glyph ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
