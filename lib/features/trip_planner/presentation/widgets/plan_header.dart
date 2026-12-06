/*
============================================================================
 File    : plan_header.dart
 Layer   : Presentation / Widgets
 Feature : Trip Planner
 Purpose : Hero header for the PlanPage — gradient background with a
           frosted card showing trip eyebrow, source → destination title,
           and date/style chips.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_icons.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/constants/app_dimensions.dart';
import 'package:solo_traveller_planner/core/constants/app_strings.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';
import 'package:solo_traveller_planner/core/utils/formatters.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/widgets/plan_chip.dart';

class PlanHeader extends StatelessWidget {
  const PlanHeader({super.key, required this.plan});

  final TripPlan plan;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.planHeaderHeight,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: AppColors.heroGradient,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSizes.space16,
            AppSizes.space8,
            AppSizes.space16,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSizes.iconButtonSize - 2),
              const SizedBox(height: AppSizes.space14),
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  AppSizes.space18,
                  AppSizes.space14,
                  AppSizes.space18,
                  AppSizes.space16,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withAlpha(85),
                  borderRadius: BorderRadius.circular(AppSizes.space28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.planTripEyebrow,
                      style: AppTextStyles.eyebrow
                          .copyWith(color: AppColors.orangeDeep),
                    ),
                    AppDimensions.gap4,
                    Text(
                      '${plan.source.name} → ${plan.destination.name}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.heading
                          .copyWith(fontSize: AppSizes.font3Xl - 2, height: 1.15),
                    ),
                    const SizedBox(height: AppSizes.space10),
                    Wrap(
                      spacing: AppSizes.space8,
                      runSpacing: AppSizes.space6,
                      children: [
                        PlanChip(
                          icon: AppIcons.calendar,
                          text:
                              '${fmtDate(plan.startDate)} – ${fmtDate(plan.endDate)}',
                        ),
                        PlanChip(
                          icon: AppIcons.weather,
                          text:
                              '${plan.days} days · ${plan.style.label}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}