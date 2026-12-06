/*
============================================================================
 File    : date_range_fields.dart
 Layer   : Presentation / Widgets
 Feature : Trip Planner
 Purpose : Two side-by-side date pills (start / end). Tapping either calls
           [onTap] so the parent can open its range picker. Also exposes
           DatePillField, a single read-only date pill.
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
import 'package:solo_traveller_planner/core/widgets/pill_field.dart';

/// Two side-by-side date pills (start / end). Tapping either calls [onTap]
/// so the parent can open its range picker.
class DateRangeFields extends StatelessWidget {
  const DateRangeFields({
    super.key,
    required this.range,
    required this.onTap,
    this.startLabel = AppStrings.departLabel,
    this.endLabel = AppStrings.returnLabel,
  });

  final DateTimeRange? range;
  final VoidCallback onTap;
  final String startLabel;
  final String endLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: DatePillField(
            label: startLabel,
            value: range?.start,
            onTap: onTap,
          ),
        ),
        const SizedBox(width: AppSizes.space14),
        Expanded(
          child: DatePillField(
            label: endLabel,
            value: range?.end,
            onTap: onTap,
          ),
        ),
      ],
    );
  }
}

/// A single read-only date pill.
class DatePillField extends StatelessWidget {
  const DatePillField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  String _mdy(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return PillShell(
      onTap: onTap,
      small: true,
      leadingLabelIcon: AppIcons.calendar,
      label: label,
      trailing: const Icon(
        AppIcons.calendar,
        size: AppSizes.fontXl,
        color: AppColors.brown,
      ),
      child: Padding(
        padding: EdgeInsets.only(top: AppSizes.space4),
        child: Text(
          value == null ? AppStrings.datePlaceholder : _mdy(value!),
          style: AppTextStyles.body.copyWith(
            color: value == null ? AppColors.hint : AppColors.brown,
          ),
        ),
      ),
    );
  }
}