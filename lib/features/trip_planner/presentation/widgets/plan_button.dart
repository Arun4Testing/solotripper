import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';

/// Full-width orange gradient call-to-action with a spinner while [loading].
/// Pass a null [onTap] to disable it.
class PlanButton extends StatelessWidget {
  const PlanButton({
    super.key,
    required this.loading,
    required this.onTap,
    this.label = 'Plan my trip',
    this.loadingLabel = 'Planning…',
    this.icon = Icons.auto_awesome,
  });

  final bool loading;
  final VoidCallback? onTap;
  final String label;
  final String loadingLabel;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.75 : 1,
        child: Container(
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.orange, AppColors.orangeDeep],
            ),
            borderRadius: BorderRadius.circular(36),
            boxShadow: const [
              BoxShadow(color: AppColors.orangeShadow, offset: Offset(0, 6)),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white),
                    )
                  : Icon(icon, color: Colors.white),
              const SizedBox(width: 10),
              Text(
                loading ? loadingLabel : label,
                style: GoogleFonts.fredoka(
                    fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
