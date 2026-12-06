import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/usecases/get_current_place.dart';

enum CurrentLocationStatus { idle, loading, success, failure }

class CurrentLocationState extends Equatable {
  final CurrentLocationStatus status;
  final String? label;
  final String? message;

  /// Increments on every result so repeated identical results still reach listeners.
  final int stamp;

  const CurrentLocationState({
    this.status = CurrentLocationStatus.idle,
    this.label,
    this.message,
    this.stamp = 0,
  });

  bool get isLoading => status == CurrentLocationStatus.loading;

  @override
  List<Object?> get props => [status, label, message, stamp];
}

class CurrentLocationCubit extends Cubit<CurrentLocationState> {
  final GetCurrentPlace _getCurrentPlace;

  CurrentLocationCubit(this._getCurrentPlace)
    : super(const CurrentLocationState());

  Future<void> detect() async {
    if (state.isLoading) return;
    emit(
      CurrentLocationState(
        status: CurrentLocationStatus.loading,
        stamp: state.stamp,
      ),
    );
    switch (await _getCurrentPlace()) {
      case Ok(:final value):
        emit(
          CurrentLocationState(
            status: CurrentLocationStatus.success,
            label: value,
            stamp: state.stamp + 1,
          ),
        );
      case Err(:final failure):
        emit(
          CurrentLocationState(
            status: CurrentLocationStatus.failure,
            message: failure.message,
            stamp: state.stamp + 1,
          ),
        );
    }
  }
}
