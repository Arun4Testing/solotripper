/*
============================================================================
 File    : raised_circle_button.dart
 Layer   : Presentation / Widgets (shared)
 Feature : Shared UI
 Purpose : Circular button with a solid "3D" bottom edge. Supports a
           default cream/tan style and an .accent (orange) variant for
           primary round actions such as swap.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';

class RaisedCircleButton extends StatelessWidget {
  const RaisedCircleButton({
    super.key,
    required this.child,
    required this.onTap,
    this.size = AppSizes.iconButtonSize,
    this.color = AppColors.cream,
    this.shadow = AppColors.tan,
  });

  const RaisedCircleButton.accent({
    super.key,
    required this.child,
    required this.onTap,
    this.size = AppSizes.iconButtonSizeSm,
  })  : color = AppColors.orange,
        shadow = AppColors.orangeShadow;

  final Widget child;
  final VoidCallback? onTap;
  final double size;
  final Color color;
  final Color shadow;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: shadow,
              offset: const Offset(0, AppSizes.space4),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}