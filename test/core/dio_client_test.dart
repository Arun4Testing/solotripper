import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/core/constants/api_constants.dart';
import 'package:solo_traveller_planner/core/error/exceptions.dart';
import 'package:solo_traveller_planner/core/network/dio_client.dart';

DioException _dioError(DioExceptionType type, {int? status, Object? error}) {
  final ro = RequestOptions(path: '/x');
  return DioException(
    requestOptions: ro,
    type: type,
    error: error,
    response: status == null ? null : Response(requestOptions: ro, statusCode: status),
  );
}

void main() {
  group('Expectation · proper API error handling (mapDioException)', () {
    test('all three timeout kinds map to ApiTimeoutException', () {
      for (final t in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(mapDioException(_dioError(t)), isA<ApiTimeoutException>(), reason: '$t');
      }
    });

    test('connectionError maps to NetworkException', () {
      expect(mapDioException(_dioError(DioExceptionType.connectionError)), isA<NetworkException>());
    });

    test('bad HTTP status maps to ServerException carrying the status code', () {
      final e = mapDioException(_dioError(DioExceptionType.badResponse, status: 503));
      expect(e, isA<ServerException>().having((s) => s.statusCode, 'statusCode', 503));
    });

    test('unknown error caused by a SocketException is treated as no internet', () {
      final e = mapDioException(
        _dioError(DioExceptionType.unknown, error: const SocketException('offline')),
      );
      expect(e, isA<NetworkException>());
    });

    test('other unknown / cancelled errors map to ServerException', () {
      expect(mapDioException(_dioError(DioExceptionType.unknown)), isA<ServerException>());
      expect(mapDioException(_dioError(DioExceptionType.cancel)), isA<ServerException>());
    });
  });

  group('createDio', () {
    test('uses the timeouts from ApiConstants and asks for JSON', () {
      final dio = createDio();
      expect(dio.options.connectTimeout, ApiConstants.connectTimeout);
      expect(dio.options.receiveTimeout, ApiConstants.receiveTimeout);
      expect(dio.options.headers['Accept'], 'application/json');
    });
  });

  group('API constants', () {
    test('point at the free Open-Meteo endpoints (no API key)', () {
      expect(Uri.parse(ApiConstants.geocodingUrl).host, 'geocoding-api.open-meteo.com');
      expect(Uri.parse(ApiConstants.forecastUrl).host, 'api.open-meteo.com');
      expect(ApiConstants.geocodingUrl, startsWith('https://'));
      expect(ApiConstants.forecastUrl, startsWith('https://'));
    });
  });
}
