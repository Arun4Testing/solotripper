import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/mappers/weather_share_summary.dart';
import 'package:solo_traveller_planner/features/weather/domain/entities/forecast.dart';
import 'package:solo_traveller_planner/features/weather/domain/entities/weather_day.dart';
import 'package:solo_traveller_planner/features/weather/domain/services/weather_summary.dart';
import 'package:solo_traveller_planner/features/weather/domain/usecases/get_forecast.dart';
import 'package:solo_traveller_planner/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:solo_traveller_planner/features/weather/presentation/widgets/weather_code_mapper.dart';

import '../helpers/fakes.dart';

WeatherDay _day(double min, double max) =>
    WeatherDay(date: DateTime(2026, 12, 10), code: 0, maxTemp: max, minTemp: min);

void main() {
  group('REQ 4 · WeatherBloc', () {
    late FakeWeatherRepository repo;
    late WeatherBloc bloc;

    setUp(() {
      repo = FakeWeatherRepository();
      bloc = WeatherBloc(GetForecast(repo));
    });
    tearDown(() => bloc.close());

    WeatherRequested request() => WeatherRequested(
          lat: bengaluru.lat,
          lng: bengaluru.lng,
          start: inDays(1),
          end: inDays(3),
        );

    test('starts in the initial state', () {
      expect(bloc.state, isA<WeatherInitial>());
    });

    test('Loading → Loaded with one entry per trip day', () async {
      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<WeatherLoading>(),
          isA<WeatherLoaded>().having((s) => s.forecast.days.length, 'days', 3),
        ]),
      );
      bloc.add(request());
      await expectation;
    });

    test('Loading → Failure with the message when the API fails', () async {
      repo.result = const Err(NetworkFailure());
      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<WeatherLoading>(),
          isA<WeatherFailure>().having((s) => s.message, 'message', const NetworkFailure().message),
        ]),
      );
      bloc.add(request());
      await expectation;
    });

    test('retry after a failure can succeed', () async {
      repo.result = const Err(TimeoutFailure());
      bloc.add(request());
      await bloc.stream.firstWhere((s) => s is WeatherFailure);

      repo.result = null; // API is back
      bloc.add(request());
      final loaded = await bloc.stream.firstWhere((s) => s is WeatherLoaded);
      expect((loaded as WeatherLoaded).forecast.days, isNotEmpty);
    });

    test('dates beyond the window: Loaded with an empty list and a note (no error)', () async {
      bloc.add(WeatherRequested(
        lat: 1,
        lng: 2,
        start: inDays(30),
        end: inDays(33),
      ));
      final loaded = await bloc.stream.firstWhere((s) => s is WeatherLoaded) as WeatherLoaded;
      expect(loaded.forecast.days, isEmpty);
      expect(loaded.forecast.note, isNotNull);
      expect(repo.calls, 0);
    });
  });

  group('REQ 4 · weatherSummary (used in the shared text)', () {
    test('no forecast → null', () {
      expect(weatherSummary(const []), isNull);
    });

    test('lowest min to highest max, rounded', () {
      expect(weatherSummary([_day(18.4, 24.6), _day(19, 27.4)]), '18–27°C');
    });

    test('single day', () {
      expect(weatherSummary([_day(20, 30)]), '20–30°C');
    });

    test('.5 rounds up', () {
      expect(weatherSummary([_day(19.5, 26.5)]), '20–27°C');
    });
  });

  group('REQ 4 · weatherShareSummary (state → text for sharing)', () {
    test('null while loading, failed or not requested', () {
      expect(weatherShareSummary(const WeatherInitial()), isNull);
      expect(weatherShareSummary(const WeatherLoading()), isNull);
      expect(weatherShareSummary(const WeatherFailure('x')), isNull);
    });

    test('summary once loaded', () {
      final state = WeatherLoaded(Forecast(days: [_day(18, 27)]));
      expect(weatherShareSummary(state), '18–27°C');
    });

    test('null when loaded but empty (dates out of range)', () {
      expect(weatherShareSummary(const WeatherLoaded(Forecast(days: []))), isNull);
    });
  });

  group('REQ 4 · WMO weather code → emoji and label', () {
    final expectations = <int, String>{
      0: 'Clear',
      1: 'Partly cloudy',
      3: 'Partly cloudy',
      45: 'Fog',
      48: 'Fog',
      51: 'Drizzle',
      57: 'Drizzle',
      61: 'Rain',
      67: 'Rain',
      71: 'Snow',
      77: 'Snow',
      80: 'Showers',
      82: 'Showers',
      95: 'Thunderstorm',
      99: 'Thunderstorm',
      // everything else falls back to Cloudy
      4: 'Cloudy',
      58: 'Cloudy',
      70: 'Cloudy',
      83: 'Cloudy',
      94: 'Cloudy',
    };

    expectations.forEach((code, label) {
      test('code $code → $label', () {
        expect(describeWeather(code).$2, label);
      });
    });

    test('every label comes with an emoji', () {
      for (final code in expectations.keys) {
        expect(describeWeather(code).$1, isNotEmpty);
      }
    });
  });
}
