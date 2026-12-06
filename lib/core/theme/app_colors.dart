
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary
  static const orange = Color(0xFFF29A44);
  static const orangeDeep = Color(0xFFEE6F44);
  static const orangeShadow = Color(0xFFC4492A);

  // Secondary
  static const teal = Color(0xFF14B8C8);
  static const tealDark = Color(0xFF0B7F90);

  // Text
  static const brown = Color(0xFF4A2323);
  static const brownSoft = Color(0xFF8A6A66);
  static const hint = Color(0xFFB3A29E);

  // Background
  static const cream = Color(0xFFF7F3EE);
  static const tan = Color(0xFFE3CFC0);
  static const peach = Color(0xFFE8B9A0);

  // Common
  static const white = Colors.white;
  static const black = Colors.black;
  static const transparent = Colors.transparent;
  static const error = Color(0xFFD32F2F);
  static const success = Color(0xFF388E3C);

  // Gradients
  static const primaryGradient = [
    orange,
    orangeDeep,
  ];

  static const heroGradient = [
    Color(0xFF7B8FD6),
    Color(0xFFF7A97B),
    Color(0xFFFFD08A),
  ];

  static const weatherGradient = [
    teal,
    Color(0xFF0FA3B3),
  ];
}
