import 'package:flutter/material.dart';

import '../theme/safepulse_colors.dart';

class SafePulseLogo extends StatelessWidget {
  const SafePulseLogo({super.key, this.size = 96, this.showGlow = true});

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SafePulseShieldPainter(showGlow: showGlow)),
    );
  }
}

class _SafePulseShieldPainter extends CustomPainter {
  _SafePulseShieldPainter({required this.showGlow});

  final bool showGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (showGlow) {
      final glowPaint = Paint()
        ..color = SafePulseColors.primaryMint.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
      canvas.drawCircle(Offset(w * 0.5, h * 0.48), w * 0.42, glowPaint);
    }

    // Shield outline path
    final shieldPath = Path()
      ..moveTo(w * 0.5, h * 0.08)
      ..cubicTo(w * 0.72, h * 0.12, w * 0.84, h * 0.18, w * 0.86, h * 0.24)
      ..lineTo(w * 0.86, h * 0.48)
      ..cubicTo(w * 0.86, h * 0.71, w * 0.67, h * 0.84, w * 0.5, h * 0.92)
      ..cubicTo(w * 0.33, h * 0.84, w * 0.14, h * 0.71, w * 0.14, h * 0.48)
      ..lineTo(w * 0.14, h * 0.24)
      ..cubicTo(w * 0.16, h * 0.18, w * 0.28, h * 0.12, w * 0.5, h * 0.08)
      ..close();

    final shieldFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          SafePulseColors.surfaceElevated.withValues(alpha: 0.95),
          SafePulseColors.backgroundTop.withValues(alpha: 0.95),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(shieldPath, shieldFill);

    final shieldStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [SafePulseColors.primaryMint, SafePulseColors.secondaryAqua],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(shieldPath, shieldStroke);

    // Subtle Heart inside shield
    final heartPath = Path()
      ..moveTo(w * 0.5, h * 0.68)
      ..cubicTo(w * 0.32, h * 0.56, w * 0.28, h * 0.42, w * 0.36, h * 0.34)
      ..cubicTo(w * 0.42, h * 0.28, w * 0.48, h * 0.33, w * 0.5, h * 0.38)
      ..cubicTo(w * 0.52, h * 0.33, w * 0.58, h * 0.28, w * 0.64, h * 0.34)
      ..cubicTo(w * 0.72, h * 0.42, w * 0.68, h * 0.56, w * 0.5, h * 0.68)
      ..close();

    final heartStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.036
      ..strokeJoin = StrokeJoin.round
      ..color = SafePulseColors.primaryMint.withValues(alpha: 0.85);
    canvas.drawPath(heartPath, heartStroke);

    // Crisp white ECG pulse line cutting through shield & heart
    final ecgPath = Path()
      ..moveTo(w * 0.16, h * 0.49)
      ..lineTo(w * 0.33, h * 0.49)
      ..lineTo(w * 0.39, h * 0.38)
      ..lineTo(w * 0.46, h * 0.61)
      ..lineTo(w * 0.53, h * 0.31)
      ..lineTo(w * 0.59, h * 0.56)
      ..lineTo(w * 0.65, h * 0.49)
      ..lineTo(w * 0.84, h * 0.49);

    final ecgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.042
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white;
    canvas.drawPath(ecgPath, ecgPaint);
  }

  @override
  bool shouldRepaint(covariant _SafePulseShieldPainter oldDelegate) =>
      oldDelegate.showGlow != showGlow;
}

class SafePulseBrandHeader extends StatelessWidget {
  const SafePulseBrandHeader({super.key, this.subtitle, this.logoSize = 36});

  final String? subtitle;
  final double logoSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SafePulseLogo(size: logoSize, showGlow: false),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                children: [
                  TextSpan(
                    text: 'Safe',
                    style: TextStyle(color: Colors.white),
                  ),
                  TextSpan(
                    text: 'Pulse',
                    style: TextStyle(color: SafePulseColors.primaryMint),
                  ),
                ],
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: const TextStyle(
                  fontSize: 11,
                  color: SafePulseColors.textSecondary,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
