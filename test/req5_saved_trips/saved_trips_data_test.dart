import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solo_traveller_planner/core/constants/app_constants.dart';
import 'package:solo_traveller_planner/core/error/exceptions.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/saved_trips/data/datasources/saved_trips_local_data_source.dart';
import 'package:solo_traveller_planner/features/saved_trips/data/models/saved_trip_model.dart';
import 'package:solo_traveller_planner/features/saved_trips/data/repositories/saved_trips_repository_impl.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_style.dart';

import '../helpers/fakes.dart';

Future<SavedTripsLocalDataSource> _dataSource([Map<String, Object> initial = const {}]) async {
  SharedPreferences.setMockInitialValues(initial);
  return SavedTripsLocalDataSource(await SharedPreferences.getInstance());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('REQ 5 · SavedTripModel JSON (what is stored on the device)', () {
    test('round-trips every field of a plan', () {
      final plan = samplePlan(style: TripStyle.comfort);
      final restored = SavedTripModel.fromJson(
        jsonDecode(jsonEncode(SavedTripModel.fromEntity(plan).toJson())) as Map<String, dynamic>,
      );

      expect(restored.props, plan.props);
      expect(restored.source, chennai);
      expect(restored.destination, bengaluru);
      expect(restored.budget, plan.budget);
      expect(restored.style, TripStyle.comfort);
      expect(restored.createdAt, plan.createdAt);
    });

    test('every travel style survives', () {
      for (final style in TripStyle.values) {
        final plan = samplePlan(style: style);
        final restored = SavedTripModel.fromJson(SavedTripModel.fromEntity(plan).toJson());
        expect(restored.style, style);
      }
    });

    test('an unknown style in storage is rejected instead of silently changed', () {
      final json = SavedTripModel.fromEntity(samplePlan()).toJson()..['style'] = 'luxury';
      expect(() => SavedTripModel.fromJson(json), throwsArgumentError);
    });
  });

  group('REQ 5 · SavedTripsLocalDataSource (SharedPreferences)', () {
    test('starts empty', () async {
      expect((await _dataSource()).getTrips(), isEmpty);
    });

    test('saves a plan and reads it back', () async {
      final ds = await _dataSource();
      final plan = samplePlan();
      await ds.saveTrip(SavedTripModel.fromEntity(plan));

      final trips = ds.getTrips();
      expect(trips, hasLength(1));
      expect(trips.single.props, plan.props);
    });

    test('lists newest first', () async {
      final ds = await _dataSource();
      await ds.saveTrip(SavedTripModel.fromEntity(samplePlan(id: 'first')));
      await ds.saveTrip(SavedTripModel.fromEntity(samplePlan(id: 'second')));
      await ds.saveTrip(SavedTripModel.fromEntity(samplePlan(id: 'third')));

      expect(ds.getTrips().map((t) => t.id), ['third', 'second', 'first']);
    });

    test('saving the same plan twice updates it instead of duplicating', () async {
      final ds = await _dataSource();
      await ds.saveTrip(SavedTripModel.fromEntity(samplePlan(id: 'x', style: TripStyle.budget)));
      await ds.saveTrip(SavedTripModel.fromEntity(samplePlan(id: 'x', style: TripStyle.comfort)));

      final trips = ds.getTrips();
      expect(trips, hasLength(1));
      expect(trips.single.style, TripStyle.comfort);
    });

    test('deletes only the requested plan', () async {
      final ds = await _dataSource();
      await ds.saveTrip(SavedTripModel.fromEntity(samplePlan(id: 'keep')));
      await ds.saveTrip(SavedTripModel.fromEntity(samplePlan(id: 'drop')));

      await ds.deleteTrip('drop');
      expect(ds.getTrips().map((t) => t.id), ['keep']);
    });

    test('deleting an unknown id is harmless', () async {
      final ds = await _dataSource();
      await ds.saveTrip(SavedTripModel.fromEntity(samplePlan(id: 'a')));
      await ds.deleteTrip('nope');
      expect(ds.getTrips(), hasLength(1));
    });

    test('plans persist: a new data source on the same storage still sees them', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await SavedTripsLocalDataSource(prefs).saveTrip(SavedTripModel.fromEntity(samplePlan(id: 'p')));

      final reopened = SavedTripsLocalDataSource(prefs);
      expect(reopened.getTrips().map((t) => t.id), ['p']);
      expect(prefs.getStringList(AppConstants.savedTripsKey), isNotNull);
    });

    test('corrupted storage → CacheException', () async {
      final ds = await _dataSource({
        AppConstants.savedTripsKey: ['this is not json'],
      });
      expect(ds.getTrips, throwsA(isA<CacheException>()));
    });

    test('stored data with a missing field → CacheException', () async {
      final ds = await _dataSource({
        AppConstants.savedTripsKey: [jsonEncode({'id': 'only-an-id'})],
      });
      expect(ds.getTrips, throwsA(isA<CacheException>()));
    });
  });

  group('REQ 5 · SavedTripsRepositoryImpl', () {
    Future<SavedTripsRepositoryImpl> repo([Map<String, Object> initial = const {}]) async =>
        SavedTripsRepositoryImpl(await _dataSource(initial));

    test('save → list → delete round trip', () async {
      final r = await repo();
      final plan = samplePlan(id: 'trip-1');

      expect(await r.saveTrip(plan), isA<Ok<void>>());

      final listed = ((await r.getTrips()) as Ok<List<TripPlan>>).value;
      expect(listed.map((t) => t.id), ['trip-1']);
      expect(listed.single.destination, bengaluru);

      expect(await r.deleteTrip('trip-1'), isA<Ok<void>>());
      expect(((await r.getTrips()) as Ok<List<TripPlan>>).value, isEmpty);
    });

    test('corrupted storage → Err(CacheFailure) instead of a crash', () async {
      final r = await repo({
        AppConstants.savedTripsKey: ['garbage'],
      });
      expect(((await r.getTrips()) as Err<List<TripPlan>>).failure, isA<CacheFailure>());
    });

    test('saving on top of corrupted storage reports CacheFailure', () async {
      final r = await repo({
        AppConstants.savedTripsKey: ['garbage'],
      });
      expect(((await r.saveTrip(samplePlan())) as Err<void>).failure, isA<CacheFailure>());
    });
  });
}
