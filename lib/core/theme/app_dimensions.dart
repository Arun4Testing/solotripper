
import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';

class AppDimensions {
  AppDimensions._();

  // Common padding
  static const EdgeInsets paddingAll = EdgeInsets.all(AppSizes.space16);
  static const EdgeInsets screenPadding = EdgeInsets.all(AppSizes.space20);
  static const EdgeInsets cardPadding = EdgeInsets.all(AppSizes.cardPadding);

  static const EdgeInsets horizontalPadding =
      EdgeInsets.symmetric(horizontal: AppSizes.space16);

  static const EdgeInsets verticalPadding =
      EdgeInsets.symmetric(vertical: AppSizes.space16);

  // Card padding
  static const EdgeInsets cardContentPadding =
      EdgeInsets.fromLTRB(18, 18, 18, 16);

  // Button padding
  static const EdgeInsets buttonPadding =
      EdgeInsets.symmetric(horizontal: 20, vertical: 11);

  // Input padding
  static const EdgeInsets inputPadding =
      EdgeInsets.symmetric(horizontal: 14, vertical: 12);

  // Common gaps
  static const SizedBox gap4 = SizedBox(height: AppSizes.space4);
  static const SizedBox gap8 = SizedBox(height: AppSizes.space8);
  static const SizedBox gap12 = SizedBox(height: AppSizes.space12);
  static const SizedBox gap16 = SizedBox(height: AppSizes.space16);
  static const SizedBox gap20 = SizedBox(height: AppSizes.space20);
  static const SizedBox gap24 = SizedBox(height: AppSizes.space24);

  static const SizedBox horizontalGap8 =
      SizedBox(width: AppSizes.space8);

  static const SizedBox horizontalGap12 =
      SizedBox(width: AppSizes.space12);

  static const SizedBox horizontalGap16 =
      SizedBox(width: AppSizes.space16);
}
