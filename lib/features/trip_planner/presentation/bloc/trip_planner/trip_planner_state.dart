part of 'trip_planner_bloc.dart';

sealed class TripPlannerState extends Equatable {
  const TripPlannerState();
  @override
  List<Object?> get props => [];
}

final class TripPlannerInitial extends TripPlannerState {
  const TripPlannerInitial();
}

final class TripPlannerLoading extends TripPlannerState {
  const TripPlannerLoading();
}

final class TripPlannerSuccess extends TripPlannerState {
  final TripPlan plan;
  const TripPlannerSuccess(this.plan);
  @override
  List<Object?> get props => [plan];
}

final class TripPlannerFailure extends TripPlannerState {
  final String message;
  const TripPlannerFailure(this.message);
  @override
  List<Object?> get props => [message];
}
