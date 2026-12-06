/*
============================================================================
 File    : weather_retry_button.dart
 Layer   : Presentation / Widgets
 Feature : Weather
 Purpose : Small pill-shaped gradient "Retry" button shown in the
           WeatherCard failure state.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_icons.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/constants/app_strings.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_decorations.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';

class WeatherRetryButton extends StatelessWidget {
  const WeatherRetryButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.space18,
          vertical: AppSizes.space10,
        ),
        decoration: AppDecorations.primaryButton.copyWith(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              AppIcons.retry,
              color: AppColors.white,
              size: AppSizes.fontXl,
            ),
            const SizedBox(width: AppSizes.space8),
            Text(
              AppStrings.retry,
              style: AppTextStyles.button.copyWith(
                fontSize: AppSizes.fontLg - 1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}