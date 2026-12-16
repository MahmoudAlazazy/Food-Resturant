import 'package:material_ui/material_ui.dart';

const ink = Color(0xFF13192A);
const muted = Color(0xFF535E71);
const green = Color(0xFF0D8548);
const mint = Color(0xFFE0F6E6);
const line = Color(0xFFEDF0F5);
const pale = Color(0xFFF1F3F8);

BoxDecoration surface({double radius = 18, Color color = Colors.white}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: line),
      boxShadow: const [
        BoxShadow(
          color: Color(0x071C3048),
          blurRadius: 12,
          offset: Offset(0, 3),
        ),
      ],
    );

class GreenButton extends StatelessWidget {
  const GreenButton(this.label, this.icon, this.onPressed, {super.key});
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: const LinearGradient(
        colors: [Color(0xFF2CB55E), green],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x23158748),
          blurRadius: 12,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 21),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        shadowColor: Colors.transparent,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 19),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.active, {super.key});
  final bool active;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: active ? mint : const Color(0xFFF0F1F4),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 9, color: active ? green : muted),
        const SizedBox(width: 5),
        Text(
          active ? 'Active' : 'Inactive',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            color: active ? green : muted,
          ),
        ),
      ],
    ),
  );
}

/// Madar marks traced from the design proportions, as resolution-independent lines.
class PosMark extends StatelessWidget {
  const PosMark({super.key, required this.size, this.wheel = false});
  final double size;
  final bool wheel;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _PosMarkPainter(wheel));
}

class _PosMarkPainter extends CustomPainter {
  const _PosMarkPainter(this.wheel);
  final bool wheel;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF6BD16A), green],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(const Rect.fromLTWH(0, 0, 48, 48))
      ..style = PaintingStyle.stroke
      ..strokeWidth = wheel ? 4.6 : 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (wheel) {
      canvas.drawCircle(const Offset(24, 24), 18, paint);
      canvas.drawPath(
        Path()
          ..moveTo(7, 23)
          ..quadraticBezierTo(24, 13, 41, 23),
        paint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(18, 23)
          ..quadraticBezierTo(23, 31, 19, 41),
        paint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(30, 23)
          ..quadraticBezierTo(25, 31, 29, 41),
        paint,
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(24, 4)
          ..lineTo(44, 15)
          ..lineTo(44, 32)
          ..quadraticBezierTo(38, 40, 24, 45)
          ..quadraticBezierTo(10, 40, 4, 32)
          ..lineTo(4, 15)
          ..close(),
        paint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(4, 15)
          ..lineTo(24, 26)
          ..lineTo(44, 15)
          ..moveTo(24, 26)
          ..lineTo(24, 43),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PosMarkPainter oldDelegate) =>
      oldDelegate.wheel != wheel;
}
