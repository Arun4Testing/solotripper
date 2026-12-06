/*
============================================================================
 File    : round_button.dart
 Layer   : Presentation / Widgets
 Feature : Shared UI
 Purpose : Small round cream button with a drop shadow, used for the
           back navigation action in the sunset header.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';

class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: AppSizes.iconButtonSize - 2,
          height: AppSizes.iconButtonSize - 2,
          decoration: const BoxDecoration(
            color: AppColors.cream,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.tan,
                offset: Offset(0, AppSizes.space4),
              ),
            ],
          ),
          child: Icon(icon, color: AppColors.orangeDeep),
        ),
      ),
    );
  }
}