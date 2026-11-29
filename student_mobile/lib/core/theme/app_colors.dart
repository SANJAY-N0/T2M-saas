import 'package:flutter/material.dart';

/// Restrained, semantic palette. Status is never communicated by colour alone
/// (see AvailabilityBadge / OrderStatusTimeline for labels + icons).
abstract final class AppColors {
  static const Color seed = Color(0xFF2E7D52);
  static const Color primary = Color(0xFF2E7D52);
  static const Color onPrimary = Colors.white;
  static const Color accent = Color(0xFFE8703A);

  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFEF6C00);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF1565C0);
  static const Color neutral = Color(0xFF757575);

  static const Color backgroundLight = Color(0xFFF7F8F7);
  static const Color surfaceLight = Colors.white;
  static const Color outlineLight = Color(0xFFE0E5E1);

  static const Color backgroundDark = Color(0xFF0E1013);
  static const Color surfaceDark = Color(0xFF171A1E);
  static const Color outlineDark = Color(0xFF2C3135);
}
