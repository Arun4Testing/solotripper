/*
============================================================================
 File    : chip.dart
 Layer   : Presentation / Widgets
 Feature : Shared UI
 Purpose : Small rounded chip with a leading icon and label text, used
           for trip style and budget tags.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';

class ChipWidget extends StatelessWidget {
  const ChipWidget(this.icon, this.text, this.color, {super.key});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.space10,
        vertical: AppSizes.space4,
      ),
      decoration: BoxDecoration(
        color: AppColors.tan.withAlpha(35),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.iconSizeSm - 2, color: color),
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