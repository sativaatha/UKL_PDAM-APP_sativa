import 'dart:math';
import 'package:flutter/material.dart';
import 'package:pdam_app/constants/app_theme.dart';

class StripeBackground extends StatelessWidget {
  final Widget child;

  const StripeBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background with stripes
        Positioned.fill(
          child: CustomPaint(
            painter: _StripePainter(),
          ),
        ),
        child,
      ],
    );
  }
}

class _StripePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Background
    final bgPaint = Paint()..color = const Color(0xFFF0F4FF);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Diagonal stripes
    final stripePaint = Paint()
      ..color = const Color(0xFFFFB6C8).withOpacity(0.35)
      ..strokeWidth = 18
      ..style = PaintingStyle.stroke;

    const spacing = 36.0;
    final diagonal = sqrt(size.width * size.width + size.height * size.height);
    final count = (diagonal / spacing).ceil() + 2;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-pi / 4);

    for (int i = -count; i <= count; i++) {
      final x = i * spacing;
      canvas.drawLine(
        Offset(x, -diagonal),
        Offset(x, diagonal),
        stripePaint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StripePainter oldDelegate) => false;
}