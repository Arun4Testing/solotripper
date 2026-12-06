import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/features/saved_trips/domain/usecases/saved_trip_usecases.dart';
import 'package:solo_traveller_planner/features/saved_trips/presentation/bloc/saved_trips_bloc.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeSavedTripsRepository repo;
  late SavedTripsBloc bloc;

  SavedTripsBloc build() => SavedTripsBloc(
        GetSavedTrips(repo),
        SaveTrip(repo),
        DeleteTrip(repo),
      );

  setUp(() {
    repo = FakeSavedTripsRepository();
    bloc = build();
  });
  tearDown(() => bloc.close());

  Future<void> send(SavedTripsEvent e) async {
    bloc.add(e);
    await pumpEventQueue();
  }

  group('REQ 5 · SavedTripsBloc lists saved plans', () {
    test('nothing saved: loads an empty list', () async {
      await send(const SavedTripsRequested());
      expect(bloc.state.status, SavedTripsStatus.loaded);
      expect(bloc.state.trips, isEmpty);
    });

    test('loads the plans that are already stored', () async {
      repo = FakeSavedTripsRepository([samplePlan(id: 'a'), samplePlan(id: 'b')]);
      await bloc.close();
      bloc = build();

      await send(const SavedTripsRequested());
      expect(bloc.state.status, SavedTripsStatus.loaded);
      expect(bloc.state.trips.map((t) => t.id), ['a', 'b']);
    });

    test('load failure keeps the previous list and exposes the message', () async {
      await send(SavedTripSaved(samplePlan(id: 'a')));
      repo.failGet = true;
      await send(const SavedTripsRequested());

      expect(bloc.state.status, SavedTripsStatus.failure);
      expect(bloc.state.message, isNotNull);
      expect(bloc.state.trips.map((t) => t.id), ['a']);
    });

    test('retry after a load failure recovers', () async {
      repo.failGet = true;
      await send(const SavedTripsRequested());
      expect(bloc.state.status, SavedTripsStatus.failure);

      repo.failGet = false;
      await send(const SavedTripsRequested());
      expect(bloc.state.status, SavedTripsStatus.loaded);
    });
  });

  group('REQ 5 · SavedTripsBloc saves generated plans', () {
    test('saving adds the plan to the list and reports "Trip saved"', () async {
      await send(SavedTripSaved(samplePlan(id: 'new')));

      expect(bloc.state.trips.map((t) => t.id), ['new']);
      expect(bloc.state.feedback, 'Trip saved');
      expect(bloc.state.status, SavedTripsStatus.loaded);
    });

    test('newest plan is first', () async {
      await send(SavedTripSaved(samplePlan(id: 'one')));
      await send(SavedTripSaved(samplePlan(id: 'two')));
      expect(bloc.state.trips.map((t) => t.id), ['two', 'one']);
    });

    test('feedbackId increments on every save so the snackbar shows each time', () async {
      await send(SavedTripSaved(samplePlan(id: 'one')));
      final first = bloc.state.feedbackId;
      await send(SavedTripSaved(samplePlan(id: 'one'))); // same plan again
      expect(bloc.state.feedbackId, first + 1);
      expect(bloc.state.trips, hasLength(1), reason: 'not duplicated');
    });

    test('a failed save reports the error and keeps the list', () async {
      await send(SavedTripSaved(samplePlan(id: 'ok')));
      repo.failSave = true;
      await send(SavedTripSaved(samplePlan(id: 'bad')));

      expect(bloc.state.feedback, isNot('Trip saved'));
      expect(bloc.state.feedback, isNotNull);
      expect(bloc.state.trips.map((t) => t.id), ['ok']);
    });
  });

  group('REQ 5 · SavedTripsBloc deletes plans', () {
    test('deleting removes the plan and reports "Trip deleted"', () async {
      await send(SavedTripSaved(samplePlan(id: 'a')));
      await send(SavedTripSaved(samplePlan(id: 'b')));
      await send(const SavedTripDeleted('a'));

      expect(bloc.state.trips.map((t) => t.id), ['b']);
      expect(bloc.state.feedback, 'Trip deleted');
    });

    test('a failed delete reports the error and keeps the plan', () async {
      await send(SavedTripSaved(samplePlan(id: 'a')));
      repo.failDelete = true;
      await send(const SavedTripDeleted('a'));

      expect(bloc.state.trips.map((t) => t.id), ['a']);
      expect(bloc.state.feedback, isNot('Trip deleted'));
    });
  });
}
