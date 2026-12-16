import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Outlined pill with the Google mark.
class AuthGoogleButton extends StatelessWidget {
  const AuthGoogleButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          borderRadius: AppRadii.pillRadius,
          border: Border.all(color: AppColors.authOutline),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const SizedBox(
              width: 20,
              height: 20,
              child: CustomPaint(painter: GoogleMarkPainter()),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              AppStrings.continueWithGoogle,
              style: AppTypography.button.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Four colour G, drawn because the mark is not part of the icon set.
class GoogleMarkPainter extends CustomPainter {
  const GoogleMarkPainter();

  static const List<(double, double, Color)> _arcs = <(double, double, Color)>[
    (-0.30, 1.10, Color(0xFF4285F4)),
    (0.95, 2.15, Color(0xFF34A853)),
    (2.05, 3.35, Color(0xFFFBBC05)),
    (3.20, 4.95, Color(0xFFEA4335)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.width / 2 - 1.6;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.butt;
    for (final (double start, double end, Color color) in _arcs) {
      canvas.drawArc(rect, start, end - start, false, paint..color = color);
    }
    canvas.drawRect(
      Rect.fromLTRB(
        center.dx,
        center.dy - 1.6,
        center.dx + radius + 1.6,
        center.dy + 1.6,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(GoogleMarkPainter oldDelegate) => false;
}
