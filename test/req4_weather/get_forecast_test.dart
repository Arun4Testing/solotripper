import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/core/constants/app_constants.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/weather/domain/entities/forecast.dart';
import 'package:solo_traveller_planner/features/weather/domain/usecases/get_forecast.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeWeatherRepository repo;
  late GetForecast usecase;

  setUp(() {
    repo = FakeWeatherRepository();
    usecase = GetForecast(repo);
  });

  Future<Result<Forecast>> forecast(int startOffset, int endOffset) => usecase(
        lat: 12.97,
        lng: 77.59,
        start: inDays(startOffset),
        end: inDays(endOffset),
      );

  Forecast okValue(Result<Forecast> r) => (r as Ok<Forecast>).value;

  group('REQ 4 · forecast window (Open-Meteo allows about 16 days)', () {
    test('forecast horizon is 16 days', () {
      expect(AppConstants.forecastWindowDays, 16);
    });

    test('trip fully inside the window: whole range requested, no note', () async {
      final f = okValue(await forecast(1, 3));

      expect(repo.calls, 1);
      expect(repo.lastStart, inDays(1));
      expect(repo.lastEnd, inDays(3));
      expect(f.days, hasLength(3));
      expect(f.note, isNull);
    });

    test('the destination coordinates are passed to the API', () async {
      await forecast(1, 2);
      expect(repo.lastLat, 12.97);
      expect(repo.lastLng, 77.59);
    });

    test('trip ending exactly on the last forecast day is not clipped', () async {
      final f = okValue(await forecast(10, 15));
      expect(repo.lastEnd, inDays(15));
      expect(f.note, isNull);
    });

    test('trip running past the window is clipped to today + 15 and explained', () async {
      final f = okValue(await forecast(10, 25));

      expect(repo.lastStart, inDays(10));
      expect(repo.lastEnd, inDays(15));
      expect(f.days, isNotEmpty);
      expect(f.note, isNotNull);
      expect(f.note, contains('16 days'));
    });

    test('trip entirely beyond the window: API is not called, friendly note instead', () async {
      final f = okValue(await forecast(20, 24));

      expect(repo.calls, 0);
      expect(f.days, isEmpty);
      expect(f.note, contains('16 days'));
    });

    test('trip starting on day 16 (just outside) is also skipped', () async {
      final f = okValue(await forecast(16, 18));
      expect(repo.calls, 0);
      expect(f.days, isEmpty);
    });

    test('a trip that started in the past is clipped to start today', () async {
      final f = okValue(await forecast(-2, 2));

      expect(repo.lastStart, inDays(0));
      expect(repo.lastEnd, inDays(2));
      expect(f.note, isNotNull);
    });

    test('a trip entirely in the past: API is not called', () async {
      final f = okValue(await forecast(-6, -3));

      expect(repo.calls, 0);
      expect(f.days, isEmpty);
      expect(f.note, isNotNull);
    });
  });

  group('REQ 4 · API errors', () {
    test('repository failure is passed through (so the UI can show a retry)', () async {
      repo.result = const Err(NetworkFailure());
      final r = await forecast(1, 3);
      expect((r as Err<Forecast>).failure, isA<NetworkFailure>());
    });

    test('server failure is passed through', () async {
      repo.result = const Err(ServerFailure());
      final r = await forecast(1, 3);
      expect((r as Err<Forecast>).failure, isA<ServerFailure>());
    });
  });
}
