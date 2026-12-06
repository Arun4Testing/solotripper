/*
============================================================================
 File    : weather_day_row.dart
 Layer   : Presentation / Widgets
 Feature : Weather
 Purpose : Single day row inside the WeatherCard — emoji + description,
           date, and high/low temps with optional rain chance.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';
import 'package:solo_traveller_planner/features/weather/presentation/widgets/weather_code_mapper.dart';

class WeatherDayRow extends StatelessWidget {
  const WeatherDayRow({super.key, required this.day});

  final dynamic day;

  @override
  Widget build(BuildContext context) {
    final desc = describeWeather(day.code);
    return Container(
      margin: EdgeInsets.only(bottom: AppSizes.space10),
      padding: EdgeInsets.fromLTRB(
        AppSizes.space10,
        AppSizes.space10,
        AppSizes.space16,
        AppSizes.space10,
      ),
      decoration: BoxDecoration(
        color: AppColors.tan.withAlpha(3),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg - 2),
      ),
      child: Row(
        children: [
          Container(
            width: AppSizes.badgeSize - AppSizes.space4,
            height: AppSizes.badgeSize - AppSizes.space4,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.cream,
              shape: BoxShape.circle,
            ),
            child: Text(
              desc.$1,
              style: const TextStyle(fontSize: AppSizes.space24),
            ),
          ),
          const SizedBox(width: AppSizes.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEE, d MMM').format(day.date),
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: AppSizes.fontLg - 1,
                    color: AppColors.brown,
                  ),
                ),
                Text(
                  desc.$2,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: AppSizes.fontSm + 1,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${day.maxTemp.round()}° / ${day.minTemp.round()}°',
                style: AppTextStyles.subtitle.copyWith(
                  color: AppColors.orangeDeep,
                ),
              ),
              if (day.rainChance != null)
                Text(
                  '💧 ${day.rainChance}%',
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: AppSizes.fontSm + 0.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.tealDark,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}