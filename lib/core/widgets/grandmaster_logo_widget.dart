import 'package:flutter/material.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';

class GrandmasterLogoWidget extends StatelessWidget {
  final double size;

  const GrandmasterLogoWidget({
    super.key,
    this.size = 72,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.16),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.borderHairline,
          width: 1,
        ),
      ),
      child: CustomPaint(
        painter: _GrandmasterKingPainter(
          bodyColor: colors.textPrimary,
          goldColor: colors.accentGold,
          greenColor: colors.primaryCta,
        ),
      ),
    );
  }
}

class _GrandmasterKingPainter extends CustomPainter {
  final Color bodyColor;
  final Color goldColor;
  final Color greenColor;

  const _GrandmasterKingPainter({
    required this.bodyColor,
    required this.goldColor,
    required this.greenColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyPaint = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final goldPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final greenPaint = Paint()
      ..color = greenColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // 1. Gold cross & dome orb at top
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.10),
          width: w * 0.08,
          height: h * 0.16,
        ),
        const Radius.circular(1.5),
      ),
      goldPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.085),
          width: w * 0.18,
          height: h * 0.065,
        ),
        const Radius.circular(1.5),
      ),
      goldPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.24),
        width: w * 0.34,
        height: h * 0.16,
      ),
      goldPaint,
    );

    // 2. Three-pointed crown silhouette
    final crown = Path()
      ..moveTo(w * 0.34, h * 0.34)
      ..lineTo(w * 0.25, h * 0.19)
      ..lineTo(w * 0.39, h * 0.26)
      ..lineTo(w * 0.50, h * 0.16)
      ..lineTo(w * 0.61, h * 0.26)
      ..lineTo(w * 0.75, h * 0.19)
      ..lineTo(w * 0.66, h * 0.34)
      ..close();
    canvas.drawPath(crown, bodyPaint);

    // 3. Twin collar rings
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.385),
          width: w * 0.34,
          height: h * 0.04,
        ),
        const Radius.circular(4),
      ),
      bodyPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.44),
          width: w * 0.42,
          height: h * 0.045,
        ),
        const Radius.circular(5),
      ),
      bodyPaint,
    );

    // 4. Tapered stem
    final stem = Path()
      ..moveTo(w * 0.38, h * 0.485)
      ..lineTo(w * 0.62, h * 0.485)
      ..quadraticBezierTo(w * 0.60, h * 0.63, w * 0.68, h * 0.72)
      ..lineTo(w * 0.32, h * 0.72)
      ..quadraticBezierTo(w * 0.40, h * 0.63, w * 0.38, h * 0.485)
      ..close();
    canvas.drawPath(stem, bodyPaint);

    // 5. Stepped base with tournament green accent stripe
    final baseShape = Path()
      ..moveTo(w * 0.27, h * 0.745)
      ..lineTo(w * 0.73, h * 0.745)
      ..quadraticBezierTo(w * 0.75, h * 0.785, w * 0.71, h * 0.80)
      ..quadraticBezierTo(w * 0.81, h * 0.84, w * 0.79, h * 0.885)
      ..lineTo(w * 0.21, h * 0.885)
      ..quadraticBezierTo(w * 0.19, h * 0.84, w * 0.29, h * 0.80)
      ..quadraticBezierTo(w * 0.25, h * 0.785, w * 0.27, h * 0.745)
      ..close();

    canvas.save();
    canvas.clipPath(baseShape);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.74, w, h * 0.16), bodyPaint);

    final stripe = Path()
      ..moveTo(w * 0.24, h * 0.89)
      ..lineTo(w * 0.82, h * 0.89)
      ..lineTo(w * 0.82, h * 0.79)
      ..lineTo(w * 0.30, h * 0.79)
      ..lineTo(w * 0.68, h * 0.845)
      ..close();
    canvas.drawPath(stripe, greenPaint);
    canvas.restore();

    // 6. Bottom plinth
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.19, h * 0.91, w * 0.62, h * 0.055),
        const Radius.circular(3),
      ),
      bodyPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GrandmasterKingPainter oldDelegate) =>
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.goldColor != goldColor ||
      oldDelegate.greenColor != greenColor;
}
