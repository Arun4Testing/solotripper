import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/core/services/external_launcher.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/trip_links.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/trip_text.dart';

part 'trip_actions_event.dart';
part 'trip_actions_state.dart';

/// Handles every hand-off to another app: Maps, flights, trains, hotels, WhatsApp, share sheet.
class TripActionsBloc extends Bloc<TripActionsEvent, TripActionsState> {
  final ExternalLauncher _launcher;

  TripActionsBloc(this._launcher) : super(const TripActionsState()) {
    on<TripActionRequested>(_onAction);
  }

  Future<void> _onAction(
    TripActionRequested e,
    Emitter<TripActionsState> emit,
  ) async {
    final Result<void> result = switch (e.action) {
      TripAction.maps => await _launcher.open(TripLinks.maps(e.plan)),
      TripAction.flights => await _launcher.open(TripLinks.flights(e.plan)),
      TripAction.trains => await _launcher.open(TripLinks.trains(e.plan)),
      TripAction.hotels => await _launcher.open(TripLinks.hotels(e.plan)),
      TripAction.whatsapp => await _launcher.open(
        TripLinks.whatsapp(
          buildShareText(e.plan, weatherSummary: e.weatherSummary),
        ),
      ),
      TripAction.share => await _launcher.share(
        buildShareText(e.plan, weatherSummary: e.weatherSummary),
      ),
    };

    if (result is Err<void>) {
      emit(
        TripActionsState(error: result.failure.message, stamp: state.stamp + 1),
      );
    }
  }
}
