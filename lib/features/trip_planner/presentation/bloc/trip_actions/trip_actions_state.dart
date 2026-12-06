part of 'trip_actions_bloc.dart';

class TripActionsState extends Equatable {
  final String? error;

  /// Increments on every failure so repeated identical errors still reach listeners.
  final int stamp;
  const TripActionsState({this.error, this.stamp = 0});

  @override
  List<Object?> get props => [error, stamp];
}
