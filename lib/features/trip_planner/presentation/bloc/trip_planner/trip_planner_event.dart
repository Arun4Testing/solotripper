part of 'trip_planner_bloc.dart';

sealed class TripPlannerEvent extends Equatable {
  const TripPlannerEvent();
  @override
  List<Object?> get props => [];
}

final class PlanTripSubmitted extends TripPlannerEvent {
  final TripInput input;
  const PlanTripSubmitted(this.input);
  @override
  List<Object?> get props => [input];
}
