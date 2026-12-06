part of 'saved_trips_bloc.dart';

sealed class SavedTripsEvent extends Equatable {
  const SavedTripsEvent();
  @override
  List<Object?> get props => [];
}

final class SavedTripsRequested extends SavedTripsEvent {
  const SavedTripsRequested();
}

final class SavedTripSaved extends SavedTripsEvent {
  final TripPlan plan;
  const SavedTripSaved(this.plan);
  @override
  List<Object?> get props => [plan];
}

final class SavedTripDeleted extends SavedTripsEvent {
  final String id;
  const SavedTripDeleted(this.id);
  @override
  List<Object?> get props => [id];
}
