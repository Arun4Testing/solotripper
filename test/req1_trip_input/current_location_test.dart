import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/data/datasources/current_location_data_source.dart';
import 'package:solo_traveller_planner/features/trip_planner/data/repositories/current_location_repository_impl.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/usecases/get_current_place.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/current_location/current_location_cubit.dart';

import '../helpers/fakes.dart';

class _FakeLocationSource extends CurrentLocationDataSource {
  _FakeLocationSource(this.action) : super(Dio());
  final Future<String> Function() action;

  @override
  Future<String> currentPlaceLabel() => action();
}

void main() {
  group('REQ 1 · "use my current location" for the source city', () {
    group('CurrentLocationRepositoryImpl', () {
      test('returns the place label on success', () async {
        final repo = CurrentLocationRepositoryImpl(
          _FakeLocationSource(() async => 'Chennai, India'),
        );
        expect(((await repo.currentPlaceLabel()) as Ok<String>).value, 'Chennai, India');
      });

      test('shows actionable LocationException messages to the user', () async {
        final repo = CurrentLocationRepositoryImpl(
          _FakeLocationSource(() async => throw const LocationException('Please enable location services.')),
        );
        final failure = ((await repo.currentPlaceLabel()) as Err<String>).failure;
        expect(failure.message, 'Please enable location services.');
      });

      test('any other error becomes a generic, friendly failure', () async {
        final repo = CurrentLocationRepositoryImpl(
          _FakeLocationSource(() async => throw StateError('gps exploded')),
        );
        final failure = ((await repo.currentPlaceLabel()) as Err<String>).failure;
        expect(failure, isA<ValidationFailure>());
        expect(failure.message, contains('current location'));
      });
    });

    group('CurrentLocationCubit', () {
      test('success: loading → success with label, stamp increments', () async {
        final cubit = CurrentLocationCubit(GetCurrentPlace(
          FakeCurrentLocationRepository(() async => const Ok<String>('Chennai, India')),
        ));
        addTearDown(cubit.close);

        final expectation = expectLater(
          cubit.stream,
          emitsInOrder([
            isA<CurrentLocationState>().having((s) => s.isLoading, 'isLoading', true),
            isA<CurrentLocationState>()
                .having((s) => s.status, 'status', CurrentLocationStatus.success)
                .having((s) => s.label, 'label', 'Chennai, India')
                .having((s) => s.stamp, 'stamp', 1),
          ]),
        );
        await cubit.detect();
        await expectation;
      });

      test('failure: carries the message and increments stamp on each attempt', () async {
        final cubit = CurrentLocationCubit(GetCurrentPlace(
          FakeCurrentLocationRepository(
            () async => const Err<String>(ValidationFailure('Location permission was not granted.')),
          ),
        ));
        addTearDown(cubit.close);

        await cubit.detect();
        expect(cubit.state.status, CurrentLocationStatus.failure);
        expect(cubit.state.message, 'Location permission was not granted.');
        expect(cubit.state.stamp, 1);

        await cubit.detect();
        expect(cubit.state.stamp, 2, reason: 'listeners must fire again for the same error');
      });

      test('ignores a second tap while a lookup is already running', () async {
        final gate = Completer<Result<String>>();
        final repo = FakeCurrentLocationRepository(() => gate.future);
        final cubit = CurrentLocationCubit(GetCurrentPlace(repo));
        addTearDown(cubit.close);

        final first = cubit.detect();
        await cubit.detect(); // returns immediately
        expect(repo.calls, 1);

        gate.complete(const Ok<String>('Chennai, India'));
        await first;
        expect(cubit.state.status, CurrentLocationStatus.success);
      });
    });
  });
}
