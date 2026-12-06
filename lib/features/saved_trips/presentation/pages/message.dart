/*
============================================================================
 File    : message.dart
 Layer   : Presentation / Widgets
 Feature : Shared UI
 Purpose : Centered icon + text empty/error state, with an optional
           action widget shown below.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/constants/app_dimensions.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';

class Message extends StatelessWidget {
  const Message({
    super.key,
    required this.icon,
    required this.text,
    this.action,
  });

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSizes.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSizes.space72,
              height: AppSizes.space72,
              decoration: BoxDecoration(
                color: AppColors.tan.withAlpha(4),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: AppSizes.iconSizeXl + 2,
                color: AppColors.brownSoft,
              ),
            ),
            AppDimensions.gap16,
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTextStyles.title.copyWith(
                fontSize: AppSizes.fontXl - 1,
                fontWeight: FontWeight.w600,
                color: AppColors.brownSoft,
              ),
            ),
            if (action != null) ...[AppDimensions.gap16, action!],
          ],
        ),
      ),
    );
  }
}