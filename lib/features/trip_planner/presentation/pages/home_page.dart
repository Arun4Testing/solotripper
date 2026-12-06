/*
============================================================================
 File    : home_page.dart
 Layer   : Presentation / Pages
 Feature : Trip Planner
 Purpose : Home screen — provides page-level dependencies (CurrentLocation
           cubit + CitySearchController), hosts the trip form (locations,
           dates, style), and navigates to PlanPage / SavedTripsPage.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solo_traveller_planner/core/constants/app_constants.dart';
import 'package:solo_traveller_planner/core/constants/app_dimensions.dart';
import 'package:solo_traveller_planner/core/constants/app_icons.dart';
import 'package:solo_traveller_planner/core/constants/app_sizes.dart';
import 'package:solo_traveller_planner/core/constants/app_strings.dart';
import 'package:solo_traveller_planner/core/di/injection.dart';
import 'package:solo_traveller_planner/core/theme/app_colors.dart';
import 'package:solo_traveller_planner/core/utils/formatters.dart';
import 'package:solo_traveller_planner/core/utils/validators.dart';
import 'package:solo_traveller_planner/core/widgets/raised_circle_button.dart';
import 'package:solo_traveller_planner/features/saved_trips/presentation/pages/saved_trips_page.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_input.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_style.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/current_location/current_location_cubit.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/trip_planner/trip_planner_bloc.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/controllers/city_search_controller.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/pages/plan_page.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/widgets/city_autocomplete_field.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/widgets/current_location_button.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/widgets/date_range_fields.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/widgets/hero_header.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/widgets/plan_button.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/widgets/trip_style_selector.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<CurrentLocationCubit>()),
        RepositoryProvider(create: (_) => sl<CitySearchController>()),
      ],
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  TextEditingController? _source;
  TextEditingController? _destination;
  DateTimeRange? _range;
  TripStyle _style = TripStyle.standard;

  // ───────────────────────── Form logic ─────────────────────────

  void _onLocationResult(CurrentLocationState state) {
    if (state.status == CurrentLocationStatus.success) {
      _source?.text = state.label ?? '';
      FocusScope.of(context).unfocus();
    } else if (state.status == CurrentLocationStatus.failure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message ?? AppStrings.locationError)),
      );
    }
  }

  void _swapLocations() {
    final source = _source?.text ?? '';
    final destination = _destination?.text ?? '';
    _source?.value = TextEditingValue(
      text: destination,
      selection: TextSelection.collapsed(offset: destination.length),
    );
    _destination?.value = TextEditingValue(
      text: source,
      selection: TextSelection.collapsed(offset: source.length),
    );
    setState(() {});
  }

  Future<void> _pickDates() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final today = dateOnly(DateTime.now());
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: AppConstants.maxPlanningDays)),
      initialDateRange: _range,
    );

    if (picked != null) setState(() => _range = picked);
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<TripPlannerBloc>().add(
      PlanTripSubmitted(
        TripInput(
          source: _source?.text.trim() ?? '',
          destination: _destination?.text.trim() ?? '',
          startDate: _range?.start,
          endDate: _range?.end,
          style: _style,
        ),
      ),
    );
  }

  void _openSavedTrips() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const SavedTripsPage()),
  );

  // ───────────────────────── Layout ─────────────────────────

  /// Sits ABOVE the scroll view: anything beneath a SingleChildScrollView
  /// never receives taps.
  Widget _savedTripsButton() {
    return Positioned(
      top: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSizes.space16,
            AppSizes.space12,
            AppSizes.space16,
            0,
          ),
          child: RaisedCircleButton(
            onTap: _openSavedTrips,
            child: const Icon(AppIcons.save, color: AppColors.orangeDeep),
          ),
        ),
      ),
    );
  }

  Widget _locationFields() {
    final search = context.read<CitySearchController>();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          children: [
            CityAutocompleteField(
              label: AppStrings.fromLabel,
              icon: AppIcons.location,
              badgeColors: const [AppColors.teal, Color(0xFF0FA3B3)],
              search: (q) => search.search(q, CityField.source),
              onControllerReady: (c) => _source = c,
              validator: Validators.requiredField,
            ),
            AppDimensions.gap12,
            CityAutocompleteField(
              label: AppStrings.destinationLabel,
              icon: AppIcons.location,
              badgeColors: const [AppColors.orange, AppColors.orangeDeep],
              search: (q) => search.search(q, CityField.destination),
              onControllerReady: (c) => _destination = c,
              validator: Validators.requiredField,
              textInputAction: TextInputAction.done,
            ),
          ],
        ),
        Positioned(
          right: AppSizes.space24,
          top: AppSizes.space64 - AppSizes.space4,
          child: RaisedCircleButton.accent(
            onTap: _swapLocations,
            child: const Icon(
              AppIcons.swap,
              color: AppColors.white,
              size: AppSizes.iconSizeMd,
            ),
          ),
        ),
      ],
    );
  }

  Widget _form(bool loading) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        AppSizes.space20,
        AppSizes.space24,
        AppSizes.space20,
        AppSizes.space32,
      ),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.space32 + AppSizes.space4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _locationFields(),
          const SizedBox(height: AppSizes.space10),
          const CurrentLocationButton(),
          AppDimensions.gap12,
          DateRangeFields(range: _range, onTap: _pickDates),
          const SizedBox(height: AppSizes.space24 + AppSizes.space2),
          TripStyleSelector(
            selected: _style,
            onChanged: (s) => setState(() => _style = s),
          ),
          const SizedBox(height: AppSizes.space28),
          PlanButton(loading: loading, onTap: loading ? null : _submit),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<CurrentLocationCubit, CurrentLocationState>(
        listenWhen: (p, c) => p.stamp != c.stamp,
        listener: (_, state) => _onLocationResult(state),
        child: BlocConsumer<TripPlannerBloc, TripPlannerState>(
          listener: (context, state) {
            if (state is TripPlannerSuccess) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PlanPage(plan: state.plan)),
              );
            } else if (state is TripPlannerFailure) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            final loading = state is TripPlannerLoading;
            return Stack(
              children: [
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: HeroHeader(
                    eyebrow: AppStrings.homeEyebrow,
                    title: AppStrings.appName,
                  ),
                ),
                SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(
                    top: AppSizes.heroHeight - AppSizes.space120,
                  ),
                  child: _form(loading),
                ),
                _savedTripsButton(),
              ],
            );
          },
        ),
      ),
    );
  }
}
