/*
============================================================================
 File    : trip_style_selector.dart
 Layer   : Presentation / Widgets
 Feature : Trip Planner
 Purpose : "How do you like to travel?" section — a title and one raised
           tile per style (budget / standard / comfort). Selected tile uses
           the orange gradient and lifts slightly.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_icons.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/constants/app_strings.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_style.dart';

/// "How do you like to travel?" section: a title and one raised tile per style.
class TripStyleSelector extends StatelessWidget {
  const TripStyleSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.title = AppStrings.travelStyleTitle,
    this.styles = TripStyle.values,
  });

  final TripStyle selected;
  final ValueChanged<TripStyle> onChanged;
  final String title;
  final List<TripStyle> styles;

  IconData _iconFor(TripStyle s) {
    switch (s.name.toLowerCase()) {
      case 'budget':
        return AppIcons.budget;
      case 'standard':
        return AppIcons.standard;
      case 'comfort':
        return AppIcons.comfort;
      default:
        return AppIcons.explore;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: AppSizes.space4),
          child: Text(
            title,
            style: AppTextStyles.title.copyWith(fontSize: AppSizes.fontXl - 1),
          ),
        ),
        const SizedBox(height: AppSizes.space14),
        Row(
          children: [
            for (final s in styles) ...[
              Expanded(
                child: _StyleTile(
                  icon: _iconFor(s),
                  label: s.label,
                  selected: s == selected,
                  onTap: () => onChanged(s),
                ),
              ),
              if (s != styles.last) const SizedBox(width: AppSizes.space14),
            ],
          ],
        ),
      ],
    );
  }
}

class _StyleTile extends StatelessWidget {
  const _StyleTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.white : AppColors.brownSoft;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: AppSizes.animationDurationMs),
        height: AppSizes.styleTileHeight,
        transform: Matrix4.translationValues(
          0,
          selected ? -AppSizes.styleTileLift : 0,
          0,
        ),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppColors.primaryGradient,
                )
              : null,
          color: selected ? null : AppColors.cream,
          borderRadius: BorderRadius.circular(
            AppSizes.radiusXl + AppSizes.space2,
          ),
          border: selected
              ? null
              : Border.all(
                  color: AppColors.tan,
                  width: AppSizes.cardBorderWidth,
                ),
          boxShadow: [
            BoxShadow(
              color: selected ? AppColors.orangeShadow : AppColors.tan,
              offset: const Offset(0, AppSizes.cardShadowOffset),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: AppSizes.space28, color: fg),
            const SizedBox(height: AppSizes.space8),
            Text(
              label,
              style: AppTextStyles.subtitle.copyWith(
                fontSize: AppSizes.fontLg - 1,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
