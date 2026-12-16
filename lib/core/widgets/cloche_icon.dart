import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The cloche mark used by the Madar Food logo and the cuisine tile.
class ClocheIcon extends StatelessWidget {
  const ClocheIcon({
    required this.color,
    this.size = 24,
    this.strokeWidth = 2,
    super.key,
  });

  final Color color;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ClochePainter(color: color, strokeWidth: strokeWidth),
      ),
    );
  }
}

class _ClochePainter extends CustomPainter {
  const _ClochePainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawCircle(Offset(w * 0.5, h * 0.16), w * 0.08, paint);

    final Rect dome = Rect.fromLTRB(w * 0.12, h * 0.26, w * 0.88, h * 1.02);
    canvas.drawArc(dome, math.pi, math.pi, false, paint);

    canvas.drawLine(
      Offset(w * 0.04, h * 0.80),
      Offset(w * 0.96, h * 0.80),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ClochePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
