/*
============================================================================
 File    : hero_header.dart
 Layer   : Presentation / Widgets
 Feature : Trip Planner
 Purpose : Illustration with a frosted title card. Purely visual (no taps),
           so any action buttons must be layered above the page's scroll
           view.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/constants/image_constants.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';

/// Illustration with a frosted title card. Purely visual (no taps), so any
/// action buttons must be layered above the page's scroll view.
class HeroHeader extends StatelessWidget {
  const HeroHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.imageAsset = ImageConstants.hero,
    this.height = AppSizes.heroHeight,
  });

  final String eyebrow;
  final String title;
  final String imageAsset;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            imageAsset,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (_, _, _) => const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppColors.heroGradient,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSizes.space16,
                AppSizes.space12,
                AppSizes.space16,
                0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_TitleCard(eyebrow: eyebrow, title: title)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Frosted title card shown over the hero illustration.
///
/// Created: 2025-06-18
/// Modified: 2025-06-18
class _TitleCard extends StatelessWidget {
  const _TitleCard({required this.eyebrow, required this.title});
  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.heroCardHeight,
      padding: EdgeInsets.fromLTRB(
        AppSizes.space18,
        AppSizes.space12,
        AppSizes.space20,
        AppSizes.space14,
      ),
      decoration: BoxDecoration(
        color: AppColors.white.withAlpha(85),
        borderRadius: BorderRadius.circular(AppSizes.space28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            eyebrow,
            style: AppTextStyles.eyebrow.copyWith(
              color: AppColors.orangeDeep,
            ),
          ),
          const SizedBox(height: AppSizes.space2),
          Text(
            title,
            style: AppTextStyles.heading.copyWith(height: 1.15),
          ),
        ],
      ),
    );
  }
}