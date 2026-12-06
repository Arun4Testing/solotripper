/*
============================================================================
 File    : weather_card.dart
 Layer   : Presentation / Widgets
 Feature : Weather
 Purpose : Card showing the weather forecast for the trip destination —
           teal header badge, and per-day rows with emoji, description,
           temps and rain chance. Handles loading / failure (with retry) /
           loaded states from WeatherBloc.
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
import 'package:solo_traveller_planner/core/theme/app_decorations.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';
import 'package:solo_traveller_planner/core/widgets/pill_field.dart';
import 'package:solo_traveller_planner/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:solo_traveller_planner/features/weather/presentation/widgets/weather_day_row.dart';
import 'package:solo_traveller_planner/features/weather/presentation/widgets/weather_retry_button.dart';

class WeatherCard extends StatelessWidget {
  final String cityName;
  final VoidCallback onRetry;
  const WeatherCard({super.key, required this.cityName, required this.onRetry});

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
                icon: AppIcons.weather,
                colors: AppColors.weatherGradient,
              
              ),
              const SizedBox(width: AppSizes.space12),
              Expanded(
                child: Text(
                  '${AppStrings.weatherIn} $cityName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.space14),
          BlocBuilder<WeatherBloc, WeatherState>(
            builder: (context, state) => switch (state) {
              WeatherInitial() || WeatherLoading() => Padding(
                padding: EdgeInsets.symmetric(vertical: AppSizes.space16),
                child: const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.orange,
                  ),
                ),
              ),
              WeatherFailure(:final message) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message,
                    style: AppTextStyles.body.copyWith(
                      fontSize: AppSizes.fontLg - 1,
                    ),
                  ),
                  const SizedBox(height: AppSizes.space10),
                  WeatherRetryButton(onTap: onRetry),
                ],
              ),
              WeatherLoaded(:final forecast) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (forecast.days.isEmpty)
                    Text(
                      AppStrings.noForecast,
                      style: AppTextStyles.body.copyWith(
                        fontSize: AppSizes.fontLg - 1,
                      ),
                    ),
                  for (final w in forecast.days) WeatherDayRow(day: w),
                  if (forecast.note != null) ...[
                    const SizedBox(height: AppSizes.space4),
                    Text(
                      forecast.note!,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: AppSizes.fontSm + 0.5,
                      ),
                    ),
                  ],
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}
