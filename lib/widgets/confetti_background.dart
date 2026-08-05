import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ConfettiBackground extends StatelessWidget {
  final Widget child;

  const ConfettiBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _ConfettiPainter(),
          ),
        ),
        child,
      ],
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paints = [
      Paint()..color = AppColors.tertiary.withValues(alpha: 0.25),
      Paint()..color = AppColors.secondary.withValues(alpha: 0.2),
      Paint()..color = AppColors.quaternary.withValues(alpha: 0.2),
      Paint()..color = AppColors.accent.withValues(alpha: 0.15),
    ];

    // Circles
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.12), 45, paints[0]);
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.35), 30, paints[2]);
    canvas.drawCircle(Offset(size.width * 0.75, size.height * 0.65), 55, paints[1]);
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.88), 25, paints[3]);

    // Triangles (simplified as paths)
    final tri1 = Path()
      ..moveTo(size.width * 0.9, size.height * 0.4)
      ..lineTo(size.width * 0.95, size.height * 0.5)
      ..lineTo(size.width * 0.85, size.height * 0.48)
      ..close();
    canvas.drawPath(tri1, paints[0]);

    final tri2 = Path()
      ..moveTo(size.width * 0.05, size.height * 0.6)
      ..lineTo(size.width * 0.12, size.height * 0.55)
      ..lineTo(size.width * 0.1, size.height * 0.68)
      ..close();
    canvas.drawPath(tri2, paints[1]);

    // Squares
    canvas.drawRect(Rect.fromLTWH(size.width * 0.15, size.height * 0.15, 18, 18), paints[3]);
    canvas.drawRect(Rect.fromLTWH(size.width * 0.7, size.height * 0.85, 22, 22), paints[2]);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
