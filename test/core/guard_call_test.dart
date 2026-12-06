import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/core/error/exceptions.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/network/guard.dart';
import 'package:solo_traveller_planner/core/result.dart';

void main() {
  group('Expectation · proper API error handling (guardCall)', () {
    test('wraps a successful call in Ok', () async {
      final r = await guardCall<int>(() async => 42);
      expect(r, isA<Ok<int>>());
      expect((r as Ok<int>).value, 42);
    });

    final cases = <String, (Object Function(), Matcher)>{
      'NetworkException → NetworkFailure': (() => NetworkException(), isA<NetworkFailure>()),
      'ApiTimeoutException → TimeoutFailure': (() => ApiTimeoutException(), isA<TimeoutFailure>()),
      'ServerException → ServerFailure': (() => ServerException(500), isA<ServerFailure>()),
      'unknown error → UnknownFailure': (() => StateError('boom'), isA<UnknownFailure>()),
    };

    cases.forEach((name, c) {
      test(name, () async {
        final r = await guardCall<int>(() async => throw c.$1());
        expect(r, isA<Err<int>>());
        expect((r as Err<int>).failure, c.$2);
      });
    });

    test('CityNotFoundException → CityNotFoundFailure that names the city', () async {
      final r = await guardCall<int>(() async => throw CityNotFoundException('Atlantis'));
      final failure = (r as Err<int>).failure;
      expect(failure, isA<CityNotFoundFailure>());
      expect(failure.message, contains('Atlantis'));
    });
  });
}
