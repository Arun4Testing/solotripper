import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/core/constants/api_constants.dart';
import 'package:solo_traveller_planner/core/error/exceptions.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:solo_traveller_planner/features/weather/data/models/weather_day_model.dart';
import 'package:solo_traveller_planner/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:solo_traveller_planner/features/weather/domain/entities/weather_day.dart';

import '../helpers/stub_dio.dart';

Map<String, dynamic> _daily() => {
      'daily': {
        'time': ['2026-12-10', '2026-12-11'],
        'weather_code': [0, 61],
        'temperature_2m_max': [30.5, 28],
        'temperature_2m_min': [22, 21.5],
        'precipitation_probability_max': [10, null],
      },
    };

Future<List<WeatherDayModel>> _fetch(StubbedDio stub) =>
    WeatherRemoteDataSource(stub.dio).getDailyForecast(
      lat: 12.97,
      lng: 77.59,
      start: DateTime(2026, 12, 10),
      end: DateTime(2026, 12, 11),
    );

void main() {
  group('REQ 4 · WeatherRemoteDataSource sends the right Open-Meteo request', () {
    test('endpoint and coordinates', () async {
      final stub = stubDio((_) => jsonBody(_daily()));
      await _fetch(stub);

      expect(stub.lastRequest.path, ApiConstants.forecastUrl);
      expect(stub.lastRequest.queryParameters['latitude'], 12.97);
      expect(stub.lastRequest.queryParameters['longitude'], 77.59);
    });

    test('trip dates are sent as yyyy-MM-dd', () async {
      final stub = stubDio((_) => jsonBody(_daily()));
      await _fetch(stub);

      expect(stub.lastRequest.queryParameters['start_date'], '2026-12-10');
      expect(stub.lastRequest.queryParameters['end_date'], '2026-12-11');
    });

    test('asks for weather code, min/max temperature and rain probability in local time', () async {
      final stub = stubDio((_) => jsonBody(_daily()));
      await _fetch(stub);

      final daily = (stub.lastRequest.queryParameters['daily'] as String).split(',');
      expect(
        daily,
        containsAll([
          'weather_code',
          'temperature_2m_max',
          'temperature_2m_min',
          'precipitation_probability_max',
        ]),
      );
      expect(stub.lastRequest.queryParameters['timezone'], 'auto');
    });
  });

  group('REQ 4 · parsing the forecast', () {
    test('one WeatherDay per date with the right values', () async {
      final days = await _fetch(stubDio((_) => jsonBody(_daily())));

      expect(days, hasLength(2));
      expect(days[0].date, DateTime(2026, 12, 10));
      expect(days[0].code, 0);
      expect(days[0].maxTemp, 30.5);
      expect(days[0].minTemp, 22.0); // JSON int → double
      expect(days[0].rainChance, 10);
      expect(days[1].code, 61);
      expect(days[1].maxTemp, 28.0);
    });

    test('a null rain probability stays null', () async {
      final days = await _fetch(stubDio((_) => jsonBody(_daily())));
      expect(days[1].rainChance, isNull);
    });

    test('a null weather code falls back to 0', () {
      final days = WeatherDayModel.fromDaily({
        'time': ['2026-12-10'],
        'weather_code': [null],
        'temperature_2m_max': [30],
        'temperature_2m_min': [20],
        'precipitation_probability_max': [null],
      });
      expect(days.single.code, 0);
    });

    test('empty arrays give an empty list', () {
      final days = WeatherDayModel.fromDaily({
        'time': [],
        'weather_code': [],
        'temperature_2m_max': [],
        'temperature_2m_min': [],
        'precipitation_probability_max': [],
      });
      expect(days, isEmpty);
    });
  });

  group('REQ 4 · API error handling (data source)', () {
    test('timeout → ApiTimeoutException', () {
      final stub = stubDio((o) => throw dioFailure(o, DioExceptionType.receiveTimeout));
      expect(_fetch(stub), throwsA(isA<ApiTimeoutException>()));
    });

    test('offline → NetworkException', () {
      final stub = stubDio((o) => throw dioFailure(o, DioExceptionType.connectionError));
      expect(_fetch(stub), throwsA(isA<NetworkException>()));
    });

    test('HTTP 400 (e.g. dates out of range) → ServerException with the code', () {
      final stub = stubDio((_) => jsonBody({'error': true, 'reason': 'out of range'}, status: 400));
      expect(
        _fetch(stub),
        throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 400)),
      );
    });

    test('response without a "daily" object → ServerException (not a crash)', () {
      final stub = stubDio((_) => jsonBody({'unexpected': 1}));
      expect(_fetch(stub), throwsA(isA<ServerException>()));
    });

    test('malformed columns → ServerException (not a crash)', () {
      final stub = stubDio((_) => jsonBody({
            'daily': {'time': 'oops'},
          }));
      expect(_fetch(stub), throwsA(isA<ServerException>()));
    });
  });

  group('REQ 4 · WeatherRepositoryImpl maps exceptions to Failures', () {
    Future<Result<List<WeatherDay>>> run(StubbedDio stub) =>
        WeatherRepositoryImpl(WeatherRemoteDataSource(stub.dio)).getDailyForecast(
          lat: 1,
          lng: 2,
          start: DateTime(2026, 12, 10),
          end: DateTime(2026, 12, 11),
        );

    test('success → Ok(days)', () async {
      final r = await run(stubDio((_) => jsonBody(_daily())));
      expect((r as Ok<List<WeatherDay>>).value, hasLength(2));
    });

    test('timeout → TimeoutFailure', () async {
      final r = await run(stubDio((o) => throw dioFailure(o, DioExceptionType.connectionTimeout)));
      expect((r as Err<List<WeatherDay>>).failure, isA<TimeoutFailure>());
    });

    test('offline → NetworkFailure', () async {
      final r = await run(stubDio((o) => throw dioFailure(o, DioExceptionType.connectionError)));
      expect((r as Err<List<WeatherDay>>).failure, isA<NetworkFailure>());
    });

    test('HTTP 500 → ServerFailure', () async {
      final r = await run(stubDio((_) => jsonBody({}, status: 500)));
      expect((r as Err<List<WeatherDay>>).failure, isA<ServerFailure>());
    });
  });
}
