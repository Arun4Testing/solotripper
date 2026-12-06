/*
============================================================================
 File    : current_location_button.dart
 Layer   : Presentation / Widgets
 Feature : Trip Planner
 Purpose : "Use current location" text button. Spinner / disabled state
           come from [CurrentLocationCubit]; the page decides what to do
           with the result.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solo_traveller_planner/core/constants/app_icons.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/constants/app_strings.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/current_location/current_location_cubit.dart';

/// "Use current location" text button. Spinner / disabled state come from
/// [CurrentLocationCubit]; the page decides what to do with the result.
class CurrentLocationButton extends StatelessWidget {
  const CurrentLocationButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CurrentLocationCubit, CurrentLocationState>(
      buildWhen: (p, c) => p.isLoading != c.isLoading,
      builder: (context, loc) => TextButton.icon(
        onPressed: loc.isLoading
            ? null
            : () => context.read<CurrentLocationCubit>().detect(),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.tealDark,
          padding: EdgeInsets.symmetric(horizontal: AppSizes.space8),
        ),
        icon: loc.isLoading
            ? const SizedBox.square(
                dimension: AppSizes.space16,
                child: CircularProgressIndicator(
                  strokeWidth: AppSizes.space2,
                ),
              )
            : const Icon(AppIcons.currentLocation, size: AppSizes.fontXl),
        label: Text(
          AppStrings.useCurrentLocation,
          style: AppTextStyles.body.copyWith(
            fontSize: AppSizes.fontMd,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}