import 'package:flutter/material.dart';

class AppColors {
  static const Color primary        = Color(0xFFDB1540); // The "red"
  static const Color success        = Color(0xFF21B04B); // The "green"
  static const Color warning        = Color(0xFFF59E0B); // Amber/Warning token
  static const Color background     = Color(0xFFF5F5F5);
  static const Color cardBackground = Colors.white;

  // Shadow tokens
  static const List<BoxShadow> shadowCard = [
    BoxShadow(
      color: Color(0x08000000),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
    BoxShadow(
      color: Color(0x0F000000),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> shadowElevated = [
    BoxShadow(
      color: Color(0x12000000),
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x24000000),
      blurRadius: 24,
      offset: Offset(0, 12),
    ),
  ];
}
