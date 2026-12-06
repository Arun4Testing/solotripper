/*
============================================================================
 File    : trip_tile.dart
 Layer   : Presentation / Widgets
 Feature : Saved Trips
 Purpose : Card-style list tile for a saved trip — gradient badge, title,
           date range, style/budget chips, and a delete icon button.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_dimensions.dart';
import 'package:solo_traveller_planner/core/constants/app_icons.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/constants/app_strings.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_decorations.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';
import 'package:solo_traveller_planner/features/saved_trips/presentation/pages/chip.dart';

class TripTile extends StatelessWidget {
  const TripTile({
    super.key,
    required this.title,
    required this.dates,
    required this.style,
    required this.total,
    required this.onTap,
    required this.onDelete,
  });

  final String title;
  final String dates;
  final String style;
  final String total;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          AppSizes.space14,
          AppSizes.space14,
          AppSizes.space8,
          AppSizes.space14,
        ),
        decoration: AppDecorations.card,
        child: Row(
          children: [
            Container(
              width: AppSizes.badgeSize,
              height: AppSizes.badgeSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: AppColors.primaryGradient,
                ),
              ),
              child: const Icon(
                AppIcons.location,
                color: AppColors.white,
                size: AppSizes.iconSizeLg,
              ),
            ),
            const SizedBox(width: AppSizes.space14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.title.copyWith(
                      fontSize: AppSizes.fontXl - 1,
                    ),
                  ),
                  AppDimensions.gap4,
                  Text(
                    dates,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: AppSizes.fontSm + 1,
                    ),
                  ),
                  AppDimensions.gap8,
                  Wrap(
                    spacing: AppSizes.space8,
                    runSpacing: AppSizes.space6,
                    children: [
                      ChipWidget(AppIcons.standard, style, AppColors.tealDark),
                      ChipWidget(AppIcons.budget, total, AppColors.orangeDeep),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: AppStrings.delete,
              icon: const Icon(AppIcons.delete, color: AppColors.brownSoft),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
