part of 'saved_trips_bloc.dart';

enum SavedTripsStatus { loading, loaded, failure }

class SavedTripsState extends Equatable {
  final SavedTripsStatus status;
  final List<TripPlan> trips;

  /// Load error, shown in place of the list.
  final String? message;

  /// One-off result of a save/delete, shown as a snackbar.
  final String? feedback;

  /// Increments per feedback so listeners fire even for identical messages.
  final int feedbackId;

  const SavedTripsState({
    this.status = SavedTripsStatus.loading,
    this.trips = const [],
    this.message,
    this.feedback,
    this.feedbackId = 0,
  });

  @override
  List<Object?> get props => [status, trips, message, feedback, feedbackId];
}
