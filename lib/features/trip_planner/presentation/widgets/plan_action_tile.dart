/*
============================================================================
 File    : plan_action_tile.dart
 Layer   : Presentation / Widgets
 Feature : Trip Planner
 Purpose : Card-style action tile used in the PlanPage grid — gradient
           circle badge over a label, tinted teal or orange.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_dimensions.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_decorations.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';

class PlanActionTile extends StatelessWidget {
  const PlanActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.teal,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool teal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: AppDecorations.card.copyWith(
          borderRadius: BorderRadius.circular(AppSizes.space28 + AppSizes.space2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: AppSizes.space40 + AppSizes.space2,
              height: AppSizes.space40 + AppSizes.space2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: teal
                      ? AppColors.weatherGradient
                      : AppColors.primaryGradient,
                ),
              ),
              child: Icon(
                icon,
                color: AppColors.white,
                size: AppSizes.iconSizeMd + 2,
              ),
            ),
            AppDimensions.gap8,
            Text(
              label,
              style: AppTextStyles.subtitle.copyWith(
                fontSize: AppSizes.fontMd,
                fontWeight: FontWeight.w600,
                color: AppColors.brownSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}