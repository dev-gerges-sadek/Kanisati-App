import 'package:flutter/material.dart';

class AppColors {
  // Primary
  static const Color primaryBlue = Color(0xFF1A3A6B);
  static const Color primaryGold = Color(0xFFC9A84C);

  // Secondary
  static const Color lightBlue = Color(0xFF2E5FA3);
  static const Color darkGold = Color(0xFFA07830);
  static const Color accentBlue = Color(0xFF4A90D9);

  // Background Light
  static const Color backgroundLight = Color(0xFFF8F5EE);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF0EBE0);

  // Background Dark
  static const Color backgroundDark = Color(0xFF0F1F3D);
  static const Color cardDark = Color(0xFF1A2D4F);
  static const Color surfaceDark = Color(0xFF243B5E);

  // Denomination Colors
  static const Color orthodoxColor = Color(0xFF1A3A6B);
  static const Color catholicColor = Color(0xFF6B1A1A);
  static const Color evangelicalColor = Color(0xFF1A6B2E);

  // Status
  static const Color successGreen = Color(0xFF2E7D4F);
  static const Color errorRed = Color(0xFFC62828);
  static const Color warningOrange = Color(0xFFE65100);

  // Neutral
  static const Color textDark = Color(0xFF1A1A2E);
  static const Color textLight = Color(0xFFF5F5F5);
  static const Color textGrey = Color(0xFF757575);
  static const Color divider = Color(0xFFE0D5C0);

  // Color Options for Settings (5 options)
  static const List<Map<String, dynamic>> colorOptions = [
    {
      'name_ar': 'أزرق ذهبي',
      'name_en': 'Blue Gold',
      'primary': Color(0xFF1A3A6B),
      'accent': Color(0xFFC9A84C),
    },
    {
      'name_ar': 'بنفسجي فضي',
      'name_en': 'Purple Silver',
      'primary': Color(0xFF4A148C),
      'accent': Color(0xFFB0BEC5),
    },
    {
      'name_ar': 'أخضر ذهبي',
      'name_en': 'Green Gold',
      'primary': Color(0xFF1B5E20),
      'accent': Color(0xFFC9A84C),
    },
    {
      'name_ar': 'أحمر ذهبي',
      'name_en': 'Red Gold',
      'primary': Color(0xFF7B1A1A),
      'accent': Color(0xFFC9A84C),
    },
    {
      'name_ar': 'رمادي ذهبي',
      'name_en': 'Grey Gold',
      'primary': Color(0xFF37474F),
      'accent': Color(0xFFC9A84C),
    },
  ];
}
