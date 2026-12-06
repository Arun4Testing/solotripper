/*
============================================================================
 File    : plan_page.dart
 Layer   : Presentation / Pages
 Feature : Trip Planner
 Purpose : Displays a generated trip plan — hero header, budget card,
           weather card, and a grid of quick action tiles (maps, flights,
           trains, hotels, WhatsApp, share). Provides TripActionsBloc and
           WeatherBloc, hosts back/save overlay buttons.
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
import 'package:solo_traveller_planner/core/di/injection.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/theme/app_text_styles.dart';
import 'package:solo_traveller_planner/features/saved_trips/presentation/bloc/saved_trips_bloc.dart';
import 'package:solo_traveller_planner/features/saved_trips/presentation/pages/round_button.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/trip_actions/trip_actions_bloc.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/mappers/weather_share_summary.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/widgets/budget_card.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/widgets/plan_header.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/widgets/plan_action_tile.dart';
import 'package:solo_traveller_planner/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:solo_traveller_planner/features/weather/presentation/widgets/weather_card.dart';

WeatherRequested _weatherEvent(TripPlan p) => WeatherRequested(
  lat: p.destination.lat,
  lng: p.destination.lng,
  start: p.startDate,
  end: p.endDate,
);

/// Provides page-level dependencies (TripActionsBloc + WeatherBloc), then
/// shows the UI.
///
/// Created: 5-12-2026
/// Modified: 5-12-2026
class PlanPage extends StatelessWidget {
  final TripPlan plan;
  const PlanPage({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<TripActionsBloc>()),
        BlocProvider(
          create: (_) => sl<WeatherBloc>()..add(_weatherEvent(plan)),
        ),
      ],
      child: _PlanView(plan: plan),
    );
  }
}

class _PlanView extends StatelessWidget {
  final TripPlan plan;
  const _PlanView({required this.plan});

  void _act(BuildContext context, TripAction action) {
    final weather = context.read<WeatherBloc>().state;
    context.read<TripActionsBloc>().add(
      TripActionRequested(
        action,
        plan,
        weatherSummary: weatherShareSummary(weather),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MultiBlocListener(
        listeners: [
          BlocListener<TripActionsBloc, TripActionsState>(
            listenWhen: (p, c) => c.error != null && p.stamp != c.stamp,
            listener: (context, state) =>
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(state.error!))),
          ),
          BlocListener<SavedTripsBloc, SavedTripsState>(
            listenWhen: (p, c) =>
                p.feedbackId != c.feedbackId && c.feedback != null,
            listener: (context, state) {
              if (ModalRoute.of(context)?.isCurrent != true) return;
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.feedback!)));
            },
          ),
        ],
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: PlanHeader(plan: plan),
            ),
            SingleChildScrollView(
              padding: EdgeInsets.only(top: AppSizes.planHeaderOverlap),
              child: Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  minHeight:
                      MediaQuery.of(context).size.height -
                      AppSizes.planHeaderOverlap,
                ),
                padding: EdgeInsets.fromLTRB(
                  AppSizes.space20,
                  AppSizes.space24,
                  AppSizes.space20,
                  AppSizes.space32,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSizes.formSheetRadius),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BudgetCard(budget: plan.budget),
                    AppDimensions.gap16,
                    WeatherCard(
                      cityName: plan.destination.name,
                      onRetry: () =>
                          context.read<WeatherBloc>().add(_weatherEvent(plan)),
                    ),
                    const SizedBox(height: AppSizes.space28),
                    Padding(
                      padding: EdgeInsets.only(left: AppSizes.space4),
                      child: Text(
                        AppStrings.planDetailsTitle,
                        style: AppTextStyles.title,
                      ),
                    ),
                    const SizedBox(height: AppSizes.space14),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: AppSizes.space16,
                      crossAxisSpacing: AppSizes.space14,
                      childAspectRatio: 1,
                      children: [
                        PlanActionTile(
                          icon: Icons.map_outlined,
                          label: AppStrings.actionMaps,
                          teal: true,
                          onTap: () => _act(context, TripAction.maps),
                        ),
                        PlanActionTile(
                          icon: AppIcons.transport,
                          label: AppStrings.actionFlights,
                          teal: false,
                          onTap: () => _act(context, TripAction.flights),
                        ),
                        PlanActionTile(
                          icon: Icons.train_outlined,
                          label: AppStrings.actionTrains,
                          teal: true,
                          onTap: () => _act(context, TripAction.trains),
                        ),
                        PlanActionTile(
                          icon: AppIcons.hotel,
                          label: AppStrings.actionHotels,
                          teal: false,
                          onTap: () => _act(context, TripAction.hotels),
                        ),
                        PlanActionTile(
                          icon: Icons.chat_outlined,
                          label: AppStrings.actionWhatsApp,
                          teal: true,
                          onTap: () => _act(context, TripAction.whatsapp),
                        ),
                        PlanActionTile(
                          icon: AppIcons.share,
                          label: AppStrings.actionShare,
                          teal: false,
                          onTap: () => _act(context, TripAction.share),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            _topButtons(context),
          ],
        ),
      ),
    );
  }

  /// Back / save buttons sit ABOVE the scroll view. Widgets underneath a
  /// SingleChildScrollView never receive taps, so the save button did nothing.
  Widget _topButtons(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSizes.space16,
            AppSizes.space8,
            AppSizes.space16,
            0,
          ),
          child: Row(
            children: [
              RoundButton(
                tooltip: AppStrings.back,
                icon: AppIcons.back,
                onTap: () {
                  Navigator.pop(context);
                  FocusManager.instance.primaryFocus?.unfocus();
                },
              ),
              const Spacer(),
              BlocBuilder<SavedTripsBloc, SavedTripsState>(
                builder: (context, state) {
                  final isSaved = state.trips.any((trip) => trip.id == plan.id);

                  return RoundButton(
                    tooltip: AppStrings.saveTrip,
                    icon: isSaved ? Icons.bookmark : AppIcons.save,
                    onTap: () {
                      if (isSaved) {
                        context.read<SavedTripsBloc>().add(
                          SavedTripDeleted(plan.id),
                        );
                      } else {
                        context.read<SavedTripsBloc>().add(
                          SavedTripSaved(plan),
                        );
                      }
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
