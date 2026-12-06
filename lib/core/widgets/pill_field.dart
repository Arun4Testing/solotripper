/*
============================================================================
 File    : pill_shell.dart
 Layer   : Presentation / Widgets (shared)
 Feature : Shared UI
 Purpose : PillShell — rounded "label + value" field shell with optional
           leading widget, leading label icon, trailing widget and tap
           handler. CircleBadge — gradient icon circle shown at the start
           of a PillShell.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_decorations.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';

class PillShell extends StatelessWidget {
  const PillShell({
    super.key,
    required this.label,
    required this.child,
    this.leading,
    this.leadingLabelIcon,
    this.trailing,
    this.onTap,
    this.small = false,
  });

  final String label;
  final Widget child;
  final Widget? leading;
  final IconData? leadingLabelIcon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final labelRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leadingLabelIcon != null) ...[
          Icon(
            leadingLabelIcon,
            size: AppSizes.fontSmExtra,
            color: AppColors.orangeDeep,
          ),
          const SizedBox(width: AppSizes.space4),
        ],
        Text(label, style: AppTextStyles.label),
      ],
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          small ? AppSizes.space18 : AppSizes.space14,
          small ? AppSizes.space14 : AppSizes.space12,
          small ? AppSizes.space14 : AppSizes.space20,
          small ? AppSizes.space16 : AppSizes.space12,
        ),
        decoration: AppDecorations.input,
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSizes.space14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [labelRow, child],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class CircleBadge extends StatelessWidget {
  const CircleBadge({super.key, required this.icon, required this.colors,
     });
  final IconData icon;
  final List<Color> colors;
  // final double size;
  // final double iconSize;


  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.badgeSize,
      height: AppSizes.badgeSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Icon(icon, color: AppColors.white, size: AppSizes.iconSizeLg),
    );
  }
}