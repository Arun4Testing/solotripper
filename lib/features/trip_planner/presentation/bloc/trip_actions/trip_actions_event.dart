part of 'trip_actions_bloc.dart';

enum TripAction { maps, flights, trains, hotels, whatsapp, share }

sealed class TripActionsEvent extends Equatable {
  const TripActionsEvent();
  @override
  List<Object?> get props => [];
}

final class TripActionRequested extends TripActionsEvent {
  final TripAction action;
  final TripPlan plan;
  final String? weatherSummary;
  const TripActionRequested(this.action, this.plan, {this.weatherSummary});

  @override
  List<Object?> get props => [action, plan, weatherSummary];
}
