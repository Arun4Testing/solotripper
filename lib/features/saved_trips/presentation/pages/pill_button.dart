/*
============================================================================
 File    : pill_button.dart
 Layer   : Presentation / Widgets
 Feature : Shared UI
 Purpose : Pill-shaped gradient button with an icon and label, used for
           primary actions like Retry.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_decorations.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.space20,
          vertical: AppSizes.space10 + 1,
        ),
        decoration: AppDecorations.primaryButton.copyWith(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.white, size: AppSizes.fontXl),
            const SizedBox(width: AppSizes.space8),
            Text(
              label,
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