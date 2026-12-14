import 'package:flutter/material.dart';

/// أيقونات مرسومة يدويًا للشريط السفلي، بخطوط رفيعة متناسقة مع التصميم.
enum AppNavKind { home, mushaf, khatma, tasbih, more }

class AppNavIcon extends StatelessWidget {
  const AppNavIcon(
      {super.key, required this.kind, required this.color, this.size = 22});

  final AppNavKind kind;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size(size, size),
        painter: _NavPainter(kind: kind, color: color),
      );
}

class _NavPainter extends CustomPainter {
  _NavPainter({required this.kind, required this.color});

  final AppNavKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = color;

    switch (kind) {
      case AppNavKind.home:
        final path = Path()
          ..moveTo(s * 0.16, s * 0.46)
          ..lineTo(s * 0.5, s * 0.16)
          ..lineTo(s * 0.84, s * 0.46)
          ..moveTo(s * 0.26, s * 0.42)
          ..lineTo(s * 0.26, s * 0.84)
          ..lineTo(s * 0.74, s * 0.84)
          ..lineTo(s * 0.74, s * 0.42);
        canvas.drawPath(path, p);
        break;
      case AppNavKind.mushaf:
        final left = Path()
          ..moveTo(s * 0.5, s * 0.28)
          ..cubicTo(s * 0.38, s * 0.2, s * 0.24, s * 0.19, s * 0.16, s * 0.22)
          ..lineTo(s * 0.16, s * 0.78)
          ..cubicTo(s * 0.26, s * 0.75, s * 0.39, s * 0.76, s * 0.5, s * 0.84);
        final right = Path()
          ..moveTo(s * 0.5, s * 0.28)
          ..cubicTo(s * 0.62, s * 0.2, s * 0.76, s * 0.19, s * 0.84, s * 0.22)
          ..lineTo(s * 0.84, s * 0.78)
          ..cubicTo(s * 0.74, s * 0.75, s * 0.61, s * 0.76, s * 0.5, s * 0.84);
        canvas.drawPath(left, p);
        canvas.drawPath(right, p);
        canvas.drawLine(Offset(s * 0.5, s * 0.28), Offset(s * 0.5, s * 0.84), p);
        break;
      case AppNavKind.khatma:
        final rect =
            Rect.fromCircle(center: Offset(s / 2, s / 2), radius: s * 0.32);
        canvas.drawArc(rect, -1.9, 4.4, false, p);
        canvas.drawCircle(Offset(s * 0.5, s * 0.18), s * 0.055, dot);
        canvas.drawCircle(Offset(s * 0.5, s * 0.5), s * 0.06, dot);
        break;
      case AppNavKind.tasbih:
        const centers = [
          [0.50, 0.14], [0.75, 0.26], [0.86, 0.52], [0.72, 0.78],
          [0.50, 0.88], [0.28, 0.78], [0.14, 0.52], [0.25, 0.26],
        ];
        for (final c in centers) {
          canvas.drawCircle(Offset(s * c[0], s * c[1]), s * 0.055, dot);
        }
        break;
      case AppNavKind.more:
        for (final dx in [0.24, 0.5, 0.76]) {
          canvas.drawCircle(Offset(s * dx, s * 0.5), s * 0.06, dot);
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _NavPainter old) =>
      old.kind != kind || old.color != color;
}
