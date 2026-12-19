import 'package:flutter/material.dart';

abstract final class SafePulseColors {
  static const Color backgroundTop = Color(0xFF04101C);
  static const Color backgroundBottom = Color(0xFF082032);
  static const Color surfaceCard = Color(0xFF0E2538);
  static const Color surfaceElevated = Color(0xFF132E44);
  static const Color glassBorder = Color.fromRGBO(46, 230, 168, 0.16);
  static const Color glassBorderStrong = Color.fromRGBO(46, 230, 168, 0.35);

  static const Color primaryMint = Color(0xFF2EE6A8);
  static const Color primaryEmerald = Color(0xFF1BD1A5);
  static const Color secondaryAqua = Color(0xFF22D3EE);

  static const Color statusHealthy = Color(0xFF22C55E);
  static const Color statusCaution = Color(0xFFF59E0B);
  static const Color statusCritical = Color(0xFFFF4D5E);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFA7B8C9);
  static const Color textDark = Color(0xFF041421);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundTop, backgroundBottom],
  );

  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    colors: [primaryMint, primaryEmerald],
  );
}
