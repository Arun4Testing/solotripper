/*
============================================================================
 File    : plan_chip.dart
 Layer   : Presentation / Widgets
 Feature : Trip Planner
 Purpose : Small outlined chip with a leading icon and label, used on the
           PlanPage hero header for dates and trip style.
  Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';

class PlanChip extends StatelessWidget {
  const PlanChip({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.space10,
        vertical: AppSizes.space6 - 1,
      ),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.tan, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.iconSizeSm - 2, color: AppColors.orangeDeep),
          const SizedBox(width: AppSizes.space4 + 1),
          Text(
            text,
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: AppSizes.fontSm + 0.5,
            ),
          ),
        ],
      ),
    );
  }
}