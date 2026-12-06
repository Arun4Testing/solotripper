import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/saved_trips/domain/usecases/saved_trip_usecases.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';

part 'saved_trips_event.dart';
part 'saved_trips_state.dart';

class SavedTripsBloc extends Bloc<SavedTripsEvent, SavedTripsState> {
  final GetSavedTrips _get;
  final SaveTrip _save;
  final DeleteTrip _delete;

  SavedTripsBloc(this._get, this._save, this._delete)
    : super(const SavedTripsState()) {
    on<SavedTripsRequested>(_onRequested);
    on<SavedTripSaved>(_onSaved);
    on<SavedTripDeleted>(_onDeleted);
  }

  Future<void> _onRequested(
    SavedTripsRequested e,
    Emitter<SavedTripsState> emit,
  ) async {
    emit(
      SavedTripsState(
        status: SavedTripsStatus.loading,
        trips: state.trips,
        feedbackId: state.feedbackId,
      ),
    );
    await _reload(emit);
  }

  Future<void> _onSaved(SavedTripSaved e, Emitter<SavedTripsState> emit) async {
    switch (await _save(e.plan)) {
      case Ok():
        await _reload(emit, feedback: 'Trip saved');
      case Err(:final failure):
        _emitFeedback(emit, failure.message);
    }
  }

  Future<void> _onDeleted(
    SavedTripDeleted e,
    Emitter<SavedTripsState> emit,
  ) async {
    switch (await _delete(e.id)) {
      case Ok():
        await _reload(emit, feedback: 'Trip deleted');
      case Err(:final failure):
        _emitFeedback(emit, failure.message);
    }
  }

  Future<void> _reload(
    Emitter<SavedTripsState> emit, {
    String? feedback,
  }) async {
    switch (await _get()) {
      case Ok(:final value):
        emit(
          SavedTripsState(
            status: SavedTripsStatus.loaded,
            trips: value,
            feedback: feedback,
            feedbackId: feedback == null
                ? state.feedbackId
                : state.feedbackId + 1,
          ),
        );
      case Err(:final failure):
        emit(
          SavedTripsState(
            status: SavedTripsStatus.failure,
            trips: state.trips,
            message: failure.message,
            feedbackId: state.feedbackId,
          ),
        );
    }
  }

  void _emitFeedback(Emitter<SavedTripsState> emit, String feedback) {
    emit(
      SavedTripsState(
        status: state.status,
        trips: state.trips,
        feedback: feedback,
        feedbackId: state.feedbackId + 1,
      ),
    );
  }
}
