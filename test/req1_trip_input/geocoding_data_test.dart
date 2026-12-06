import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/core/constants/api_constants.dart';
import 'package:solo_traveller_planner/core/error/exceptions.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/data/datasources/geocoding_remote_data_source.dart';
import 'package:solo_traveller_planner/features/trip_planner/data/repositories/geocoding_repository_impl.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';

import '../helpers/stub_dio.dart';

const _chennaiJson = {
  'name': 'Chennai',
  'country': 'India',
  'latitude': 13.08784,
  'longitude': 80.27847,
};

void main() {
  group('REQ 1 · GeocodingRemoteDataSource.geocode', () {
    test('calls the Open-Meteo geocoding endpoint with the city name', () async {
      final stub = stubDio((_) => jsonBody({'results': [_chennaiJson]}));
      await GeocodingRemoteDataSource(stub.dio).geocode('Chennai');

      final req = stub.lastRequest;
      expect(req.path, ApiConstants.geocodingUrl);
      expect(req.queryParameters['name'], 'Chennai');
      expect(req.queryParameters['count'], 1);
      expect(req.queryParameters['format'], 'json');
    });

    test('parses name, country and coordinates of the first match', () async {
      final stub = stubDio((_) => jsonBody({'results': [_chennaiJson]}));
      final city = await GeocodingRemoteDataSource(stub.dio).geocode('Chennai');

      expect(city.name, 'Chennai');
      expect(city.country, 'India');
      expect(city.lat, closeTo(13.08784, 1e-6));
      expect(city.lng, closeTo(80.27847, 1e-6));
      expect(city.label, 'Chennai, India');
    });

    test('a missing country becomes an empty string and the label is just the name', () async {
      final stub = stubDio((_) => jsonBody({
            'results': [
              {'name': 'Nowhere', 'latitude': 1, 'longitude': 2},
            ],
          }));
      final city = await GeocodingRemoteDataSource(stub.dio).geocode('Nowhere');
      expect(city.country, '');
      expect(city.label, 'Nowhere');
      expect(city.lat, 1.0);
    });

    test('no "results" key (what Open-Meteo returns for no match) → CityNotFoundException', () async {
      final stub = stubDio((_) => jsonBody({'generationtime_ms': 0.4}));
      expect(
        GeocodingRemoteDataSource(stub.dio).geocode('Atlantis'),
        throwsA(isA<CityNotFoundException>().having((e) => e.city, 'city', 'Atlantis')),
      );
    });

    test('empty results list → CityNotFoundException', () async {
      final stub = stubDio((_) => jsonBody({'results': []}));
      expect(
        GeocodingRemoteDataSource(stub.dio).geocode('Atlantis'),
        throwsA(isA<CityNotFoundException>()),
      );
    });

    test('timeout → ApiTimeoutException', () {
      final stub = stubDio((o) => throw dioFailure(o, DioExceptionType.connectionTimeout));
      expect(GeocodingRemoteDataSource(stub.dio).geocode('Chennai'), throwsA(isA<ApiTimeoutException>()));
    });

    test('no connection → NetworkException', () {
      final stub = stubDio((o) => throw dioFailure(o, DioExceptionType.connectionError));
      expect(GeocodingRemoteDataSource(stub.dio).geocode('Chennai'), throwsA(isA<NetworkException>()));
    });

    test('HTTP 500 → ServerException with the status code', () {
      final stub = stubDio((_) => jsonBody({'error': true}, status: 500));
      expect(
        GeocodingRemoteDataSource(stub.dio).geocode('Chennai'),
        throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500)),
      );
    });

    test('unexpected response shape → ServerException (not a crash)', () {
      final stub = stubDio((_) => jsonBody(['not', 'a', 'map']));
      expect(GeocodingRemoteDataSource(stub.dio).geocode('Chennai'), throwsA(isA<ServerException>()));
    });

    test('a result without coordinates → ServerException (not a crash)', () {
      final stub = stubDio((_) => jsonBody({
            'results': [
              {'name': 'Broken'},
            ],
          }));
      expect(GeocodingRemoteDataSource(stub.dio).geocode('Broken'), throwsA(isA<ServerException>()));
    });
  });

  group('REQ 1 · GeocodingRemoteDataSource.search (autocomplete)', () {
    test('asks for up to 8 matches by default', () async {
      final stub = stubDio((_) => jsonBody({'results': [_chennaiJson]}));
      await GeocodingRemoteDataSource(stub.dio).search('chen');
      expect(stub.lastRequest.queryParameters['count'], 8);
      expect(stub.lastRequest.queryParameters['name'], 'chen');
    });

    test('parses every match', () async {
      final stub = stubDio((_) => jsonBody({
            'results': [
              _chennaiJson,
              {'name': 'Chengalpattu', 'country': 'India', 'latitude': 12.69, 'longitude': 79.97},
            ],
          }));
      final cities = await GeocodingRemoteDataSource(stub.dio).search('che');
      expect(cities.map((c) => c.name), ['Chennai', 'Chengalpattu']);
    });

    test('no matches → empty list (not an error)', () async {
      final stub = stubDio((_) => jsonBody({'generationtime_ms': 0.2}));
      expect(await GeocodingRemoteDataSource(stub.dio).search('zzzz'), isEmpty);
    });

    test('timeout → ApiTimeoutException', () {
      final stub = stubDio((o) => throw dioFailure(o, DioExceptionType.receiveTimeout));
      expect(GeocodingRemoteDataSource(stub.dio).search('che'), throwsA(isA<ApiTimeoutException>()));
    });
  });

  group('REQ 1 · GeocodingRepositoryImpl turns exceptions into Failures', () {
    GeocodingRepositoryImpl repoFor(StubbedDio stub) =>
        GeocodingRepositoryImpl(GeocodingRemoteDataSource(stub.dio));

    test('success → Ok(City)', () async {
      final repo = repoFor(stubDio((_) => jsonBody({'results': [_chennaiJson]})));
      final r = await repo.geocode('Chennai');
      expect((r as Ok<City>).value.name, 'Chennai');
    });

    test('city not found → CityNotFoundFailure', () async {
      final repo = repoFor(stubDio((_) => jsonBody({})));
      expect(((await repo.geocode('Atlantis')) as Err<City>).failure, isA<CityNotFoundFailure>());
    });

    test('timeout → TimeoutFailure', () async {
      final repo = repoFor(stubDio((o) => throw dioFailure(o, DioExceptionType.connectionTimeout)));
      expect(((await repo.geocode('Chennai')) as Err<City>).failure, isA<TimeoutFailure>());
    });

    test('offline → NetworkFailure', () async {
      final repo = repoFor(stubDio((o) => throw dioFailure(o, DioExceptionType.connectionError)));
      expect(((await repo.geocode('Chennai')) as Err<City>).failure, isA<NetworkFailure>());
    });

    test('HTTP 500 → ServerFailure', () async {
      final repo = repoFor(stubDio((_) => jsonBody({}, status: 500)));
      expect(((await repo.geocode('Chennai')) as Err<City>).failure, isA<ServerFailure>());
    });

    test('search failure → Err(List<City>) with the right failure', () async {
      final repo = repoFor(stubDio((o) => throw dioFailure(o, DioExceptionType.connectionError)));
      final r = await repo.search('che');
      expect((r as Err<List<City>>).failure, isA<NetworkFailure>());
    });
  });
}
