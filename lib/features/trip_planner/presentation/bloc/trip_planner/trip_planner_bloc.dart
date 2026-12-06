import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_input.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/usecases/generate_trip_plan.dart';

part 'trip_planner_event.dart';
part 'trip_planner_state.dart';

class TripPlannerBloc extends Bloc<TripPlannerEvent, TripPlannerState> {
  final GenerateTripPlan _generate;

  TripPlannerBloc(this._generate) : super(const TripPlannerInitial()) {
    on<PlanTripSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    PlanTripSubmitted event,
    Emitter<TripPlannerState> emit,
  ) async {
    emit(const TripPlannerLoading());
    switch (await _generate.call(event.input)) {
      case Ok(:final value):
        emit(TripPlannerSuccess(value));
      case Err(:final failure):
        emit(TripPlannerFailure(failure.message));
    }
  }
}
