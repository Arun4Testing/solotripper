
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import '../constants/app_sizes.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get heading => GoogleFonts.fredoka(
    fontSize: AppSizes.font3Xl,
    fontWeight: FontWeight.w700,
    color: AppColors.brown,
  );

  static TextStyle get title => GoogleFonts.fredoka(
    fontSize: AppSizes.fontXl,
    fontWeight: FontWeight.w700,
    color: AppColors.brown,
  );

  static TextStyle get subtitle => GoogleFonts.fredoka(
    fontSize: AppSizes.fontLg,
    fontWeight: FontWeight.w600,
    color: AppColors.brownSoft,
  );

  static TextStyle get body => GoogleFonts.nunito(
    fontSize: AppSizes.fontLg,
    fontWeight: FontWeight.w700,
    color: AppColors.brown,
  );

  static TextStyle get bodySmall => GoogleFonts.nunito(
    fontSize: AppSizes.fontSm,
    fontWeight: FontWeight.w700,
    color: AppColors.brownSoft,
  );

  static TextStyle get button => GoogleFonts.fredoka(
    fontSize: AppSizes.fontXl,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );

  static TextStyle get label => GoogleFonts.nunito(
    fontSize: AppSizes.fontSm,
    fontWeight: FontWeight.w900,
    color: AppColors.brownSoft,
  );

  static TextStyle get hint => GoogleFonts.nunito(
    fontSize: AppSizes.fontLg,
    fontWeight: FontWeight.w800,
    color: AppColors.hint,
  );

  static TextStyle get eyebrow => GoogleFonts.nunito(
  fontSize: AppSizes.fontSm,
  letterSpacing: 1.4,
  fontWeight: FontWeight.w900,
  color: AppColors.brownSoft,
);
}
