
import 'package:flutter/material.dart';
import 'app_colors.dart';
import '../constants/app_sizes.dart';

class AppDecorations {
  AppDecorations._();

  static BoxDecoration get card => BoxDecoration(
    color: AppColors.cream,
    borderRadius: BorderRadius.circular(AppSizes.radiusXl),
    border: Border.all(
      color: AppColors.tan,
      width: AppSizes.cardBorderWidth,
    ),
    boxShadow: const [
      BoxShadow(
        color: AppColors.tan,
        offset: Offset(0, AppSizes.cardShadowOffset),
      ),
    ],
  );

  static BoxDecoration get primaryButton => BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: AppColors.primaryGradient,
    ),
    borderRadius: BorderRadius.circular(AppSizes.radiusPill),
    boxShadow: const [
      BoxShadow(
        color: AppColors.orangeShadow,
        offset: Offset(0, 4),
      ),
    ],
  );

  static BoxDecoration get primaryBadge => const BoxDecoration(
    shape: BoxShape.circle,
    gradient: LinearGradient(
      colors: AppColors.primaryGradient,
    ),
  );

  static BoxDecoration get input => BoxDecoration(
    color: AppColors.cream,
    borderRadius: BorderRadius.circular(AppSizes.radiusPill),
    border: Border.all(color: AppColors.tan, width: 2),
  );
}
