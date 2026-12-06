/*
============================================================================
 File    : city_autocomplete_field.dart
 Layer   : Presentation / Widgets
 Feature : Trip Planner
 Purpose : Pill-styled city search field with a suggestions dropdown.
           Knows nothing about networking — suggestions come from the
           injected [search] callback.
 Created : 5-6-2026
 Modified: 5-6-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_icons.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/constants/app_strings.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';
import 'package:solo_traveller_planner/core/widgets/pill_field.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';

/// Pill-styled city search field with a suggestions dropdown.
/// It knows nothing about networking: suggestions come from [search].
class CityAutocompleteField extends StatelessWidget {
  const CityAutocompleteField({
    super.key,
    required this.label,
    required this.icon,
    required this.badgeColors,
    required this.search,
    this.onControllerReady,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.hint = AppStrings.searchCityHint,
  });

  final String label;
  final IconData icon;
  final List<Color> badgeColors;
  final Future<Iterable<City>> Function(String query) search;

  /// Gives the parent the text controller (for swap / current-location / submit).
  final ValueChanged<TextEditingController>? onControllerReady;
  final FormFieldValidator<String>? validator;
  final TextInputAction textInputAction;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Autocomplete<City>(
      displayStringForOption: (city) => city.label,
      optionsBuilder: (value) => search(value.text),
      onSelected: (_) => FocusScope.of(context).unfocus(),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 6,
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxHeight: AppSizes.suggestionMaxHeight,
              maxWidth: 520,
            ),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: options.length,
              itemBuilder: (context, index) {
                final city = options.elementAt(index);
                return ListTile(
                  dense: true,
                  leading: const Icon(
                    AppIcons.city,
                    color: AppColors.brownSoft,
                  ),
                  title: Text(
                    city.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(city.country),
                  onTap: () => onSelected(city),
                );
              },
            ),
          ),
        ),
      ),
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        onControllerReady?.call(controller);
        return PillShell(
          leading: CircleBadge(icon: icon, colors: badgeColors,),
          label: label,
          child: TextFormField(
            autofocus: false,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            controller: controller,
            focusNode: focusNode,
            textInputAction: textInputAction,
            onFieldSubmitted: (_) => onFieldSubmitted(),
            validator: validator,
            style: AppTextStyles.body,
            cursorColor: AppColors.orange,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.only(top: AppSizes.space4),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              hintText: hint,
              hintStyle: AppTextStyles.hint,
              errorStyle: const TextStyle(fontSize: 11, height: 1),
            ),
          ),
        );
      },
    );
  }
}