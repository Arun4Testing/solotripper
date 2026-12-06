/*
============================================================================
 File    : saved_trips_page.dart
 Layer   : Presentation / Pages
 Feature : Saved Trips
 Purpose : Lists all saved trips in a cream sheet over a sunset hero
           header. Handles loading / failure / empty states, navigates to
           PlanPage on tap, and deletes trips via SavedTripsBloc.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solo_traveller_planner/core/constants/app_dimensions.dart';
import 'package:solo_traveller_planner/core/constants/app_icons.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/constants/app_strings.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';
import 'package:solo_traveller_planner/core/utils/formatters.dart';
import 'package:solo_traveller_planner/features/saved_trips/presentation/bloc/saved_trips_bloc.dart';
import 'package:solo_traveller_planner/features/saved_trips/presentation/pages/message.dart';
import 'package:solo_traveller_planner/features/saved_trips/presentation/pages/pill_button.dart';
import 'package:solo_traveller_planner/features/saved_trips/presentation/pages/round_button.dart';
import 'package:solo_traveller_planner/features/saved_trips/presentation/pages/trip_tile.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/pages/plan_page.dart';

class SavedTripsPage extends StatelessWidget {
  const SavedTripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Sunset header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: AppSizes.heroSheetOffset,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppColors.heroGradient,
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSizes.space16,
                    AppSizes.space8,
                    AppSizes.space16,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RoundButton(
                        tooltip: AppStrings.back,
                        icon: AppIcons.back,
                        onTap: () {
                          Navigator.pop(context);
                          FocusManager.instance.primaryFocus?.unfocus();
                        },
                      ),
                      AppDimensions.gap12,
                      Container(
                        padding: EdgeInsets.fromLTRB(
                          AppSizes.space18,
                          AppSizes.space10,
                          AppSizes.space20,
                          AppSizes.space12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withAlpha(85),
                          borderRadius:
                              BorderRadius.circular(AppSizes.space28),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppStrings.savedTripsEyebrow,
                              style: AppTextStyles.eyebrow
                                  .copyWith(color: AppColors.orangeDeep),
                            ),
                            Text(
                              AppStrings.savedTrips,
                              style: AppTextStyles.heading,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Cream sheet
          Positioned.fill(
            top: AppSizes.heroSheetTop,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppSizes.space32),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppSizes.space32),
                ),
                child: BlocConsumer<SavedTripsBloc, SavedTripsState>(
                  listenWhen: (p, c) =>
                      p.feedbackId != c.feedbackId && c.feedback != null,
                  listener: (context, state) {
                    if (ModalRoute.of(context)?.isCurrent != true) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.feedback!)),
                    );
                  },
                  builder: (context, state) {
                    if (state.status == SavedTripsStatus.loading &&
                        state.trips.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: AppColors.orange,
                        ),
                      );
                    }
                    if (state.status == SavedTripsStatus.failure) {
                      return Message(
                        icon: Icons.cloud_off_outlined,
                        text: state.message ?? AppStrings.savedTripsLoadError,
                        action: PillButton(
                          label: AppStrings.retry,
                          icon: AppIcons.retry,
                          onTap: () => context.read<SavedTripsBloc>().add(
                                const SavedTripsRequested(),
                              ),
                        ),
                      );
                    }
                    if (state.trips.isEmpty) {
                      return const Message(
                        icon: Icons.bookmarks_outlined,
                        text: AppStrings.noSavedTrips,
                      );
                    }
                    return ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        AppSizes.space20,
                        AppSizes.space28,
                        AppSizes.space20,
                        AppSizes.space28,
                      ),
                      itemCount: state.trips.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSizes.space18),
                      itemBuilder: (context, i) {
                        final t = state.trips[i];
                        return TripTile(
                          title:
                              '${t.source.name} → ${t.destination.name}',
                          dates:
                              '${fmtDate(t.startDate)} – ${fmtDate(t.endDate)}',
                          style: t.style.label,
                          total: inr(t.budget.total),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PlanPage(plan: t),
                            ),
                          ),
                          onDelete: () => context.read<SavedTripsBloc>().add(
                                SavedTripDeleted(t.id),
                              ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}