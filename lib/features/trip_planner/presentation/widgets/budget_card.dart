/*
============================================================================
 File    : budget_card.dart
 Layer   : Presentation / Widgets
 Feature : Trip Planner
 Purpose : Card showing the estimated trip budget — per-category rows
           (travel, stay, food, local transport), a gradient total row, and
           an approximate/distance footnote.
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
import 'package:solo_traveller_planner/core/utils/formatters.dart';
import 'package:solo_traveller_planner/core/widgets/pill_field.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/budget.dart';

class BudgetCard extends StatelessWidget {
  final Budget budget;
  const BudgetCard({super.key, required this.budget});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        AppSizes.space18,
        AppSizes.space18,
        AppSizes.space18,
        AppSizes.space16,
      ),
      decoration: AppDecorations.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleBadge(
                icon: AppIcons.savings,
                colors: AppColors.primaryGradient,
              ),
              const SizedBox(width: AppSizes.space12),
              Text(
                AppStrings.estimatedBudget,
                style: AppTextStyles.title,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.space14),
          _row(AppIcons.transport, AppStrings.travel, budget.travel),
          _row(AppIcons.hotel, AppStrings.stay, budget.stay),
          _row(AppIcons.restaurant, AppStrings.food, budget.food),
          _row(
            AppIcons.taxi,
            AppStrings.localTransport,
            budget.localTransport,
          ),
          const SizedBox(height: AppSizes.space8),
          Container(height: 2, color: AppColors.tan),
          const SizedBox(height: AppSizes.space10),
          _totalRow(budget.total),
          const SizedBox(height: AppSizes.space10),
          Text(
            '${AppStrings.approximateBudgetNote} · ~${budget.distanceKm} km by road, round trip',
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: AppSizes.fontSm + 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, int amount) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSizes.space6 - 1),
      child: Row(
        children: [
          Container(
            width: AppSizes.space32 + AppSizes.space2,
            height: AppSizes.space32 + AppSizes.space2,
            decoration: BoxDecoration(
              color: AppColors.tan.withAlpha(45),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: AppSizes.fontXl,
              color: AppColors.brownSoft,
            ),
          ),
          const SizedBox(width: AppSizes.space12),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body.copyWith(
                fontSize: AppSizes.fontLg - 1,
              ),
            ),
          ),
          Text(
            inr(amount),
            style: AppTextStyles.body.copyWith(
              fontSize: AppSizes.fontLg - 1,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _totalRow(int amount) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSizes.space12,
        AppSizes.space10,
        AppSizes.space16,
        AppSizes.space10,
      ),
      decoration: AppDecorations.primaryButton.copyWith(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      child: Row(
        children: [
          Container(
            width: AppSizes.space32 + AppSizes.space2,
            height: AppSizes.space32 + AppSizes.space2,
            decoration: BoxDecoration(
              color: AppColors.white.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              AppIcons.budget,
              size: AppSizes.fontXl,
              color: AppColors.white,
            ),
          ),
          const SizedBox(width: AppSizes.space12),
          Expanded(
            child: Text(
              AppStrings.total,
              style: AppTextStyles.title.copyWith(
                fontSize: AppSizes.fontXl - 1,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
          ),
          Text(
            inr(amount),
            style: AppTextStyles.title.copyWith(
              fontSize: AppSizes.fontXl + 1,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}