import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solo_traveller_planner/core/constants/api_constants.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/core/utils/formatters.dart';
import 'package:solo_traveller_planner/features/saved_trips/data/datasources/saved_trips_local_data_source.dart';
import 'package:solo_traveller_planner/features/saved_trips/data/repositories/saved_trips_repository_impl.dart';
import 'package:solo_traveller_planner/features/trip_planner/data/datasources/geocoding_remote_data_source.dart';
import 'package:solo_traveller_planner/features/trip_planner/data/repositories/geocoding_repository_impl.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_input.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_style.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/budget_calculator.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/trip_links.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/trip_text.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/usecases/generate_trip_plan.dart';
import 'package:solo_traveller_planner/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:solo_traveller_planner/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:solo_traveller_planner/features/weather/domain/entities/forecast.dart';
import 'package:solo_traveller_planner/features/weather/domain/services/weather_summary.dart';
import 'package:solo_traveller_planner/features/weather/domain/usecases/get_forecast.dart';

import '../helpers/fakes.dart';
import '../helpers/stub_dio.dart';

const _geoDb = {
  'chennai': {
    'name': 'Chennai',
    'country': 'India',
    'latitude': 13.08784,
    'longitude': 80.27847,
  },
  'bengaluru': {
    'name': 'Bengaluru',
    'country': 'India',
    'latitude': 12.97194,
    'longitude': 77.59369,
  },
};

/// A fake Open-Meteo: real Dio, real data sources and repositories, no network.
StubbedDio _fakeOpenMeteo({
  bool geocodingDown = false,
  bool weatherDown = false,
}) {
  return stubDio((o) {
    if (o.path == ApiConstants.geocodingUrl) {
      if (geocodingDown) {
        throw dioFailure(o, DioExceptionType.connectionTimeout);
      }
      final hit = _geoDb[(o.queryParameters['name'] as String).toLowerCase()];
      return jsonBody(
        hit == null
            ? {'generationtime_ms': 0.1}
            : {
                'results': [hit],
              },
      );
    }
    if (o.path == ApiConstants.forecastUrl) {
      if (weatherDown) return jsonBody({'error': true}, status: 500);
      final start = DateTime.parse(o.queryParameters['start_date'] as String);
      final end = DateTime.parse(o.queryParameters['end_date'] as String);
      final n = end.difference(start).inDays + 1;
      return jsonBody({
        'daily': {
          'time': List.generate(
            n,
            (i) => fmtIso(DateTime(start.year, start.month, start.day + i)),
          ),
          'weather_code': List.filled(n, 1),
          'temperature_2m_max': List.generate(n, (i) => 30.0 + i),
          'temperature_2m_min': List.generate(n, (i) => 22.0 + i),
          'precipitation_probability_max': List.filled(n, 20),
        },
      });
    }
    throw StateError('Unexpected request to ${o.path}');
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  GenerateTripPlan planner(StubbedDio stub) => GenerateTripPlan(
    GeocodingRepositoryImpl(GeocodingRemoteDataSource(stub.dio)),
    const BudgetCalculator(),
  );

  GetForecast weather(StubbedDio stub) =>
      GetForecast(WeatherRepositoryImpl(WeatherRemoteDataSource(stub.dio)));

  TripInput input({TripStyle style = TripStyle.standard}) => TripInput(
    source: 'Chennai',
    destination: 'Bengaluru',
    startDate: inDays(3),
    endDate: inDays(5),
    style: style,
  );

  group('END TO END · every requirement through the real layers (fake network)', () {
    test(
      'plan → budget → weather → external links → share → save → list → delete',
      () async {
        final stub = _fakeOpenMeteo();

        // REQ 1: only city names, dates and style go in.
        final plan = ((await planner(stub)(input())) as Ok<TripPlan>).value;
        expect(plan.source.name, 'Chennai');
        expect(plan.destination.lat, closeTo(12.97194, 1e-6));

        // REQ 2: budget split and sum.
        final b = plan.budget;
        expect(b.travel, greaterThan(0));
        expect(b.stay, 4000); // 2 nights × ₹2,000
        expect(b.food, 2400);
        expect(b.localTransport, 1500);
        expect(b.total, b.travel + b.stay + b.food + b.localTransport);
        expect(b.distanceKm, inInclusiveRange(370, 385));

        // REQ 4: forecast for the destination, for each trip day.
        final forecast = ((await weather(stub)(
          lat: plan.destination.lat,
          lng: plan.destination.lng,
          start: plan.startDate,
          end: plan.endDate,
        )) as Ok<Forecast>).value;
        expect(forecast.days, hasLength(3));
        expect(forecast.note, isNull);
        expect(
          stub.adapter.requests.last.queryParameters['latitude'],
          plan.destination.lat,
        );

        // REQ 3: external app links and the share text.
        expect(
          TripLinks.maps(plan).queryParameters['query'],
          'Bengaluru, India',
        );
        expect(
          TripLinks.flights(plan).queryParameters['q'],
          allOf(contains('Chennai'), contains('Bengaluru')),
        );
        expect(
          TripLinks.hotels(plan).queryParameters['checkin'],
          fmtIso(plan.startDate),
        );
        final summary = weatherSummary(forecast.days);
        expect(summary, '22–32°C');
        final text = buildShareText(plan, weatherSummary: summary);
        expect(text, contains(inr(b.total)));
        expect(text, contains('Weather: 22–32°C'));
        expect(TripLinks.whatsapp(text).queryParameters['text'], text);

        // REQ 5: save, list, delete — through the real SharedPreferences layer.
        SharedPreferences.setMockInitialValues({});
        final saved = SavedTripsRepositoryImpl(
          SavedTripsLocalDataSource(await SharedPreferences.getInstance()),
        );
        await saved.saveTrip(plan);
        final listed = ((await saved.getTrips()) as Ok<List<TripPlan>>).value;
        expect(listed, hasLength(1));
        expect(listed.single.id, plan.id);
        expect(
          listed.single.budget,
          plan.budget,
        ); // both are plain Budget, fine
        expect(listed.single.source.props, plan.source.props);
        expect(listed.single.destination.props, plan.destination.props);

        await saved.deleteTrip(plan.id);
        expect(((await saved.getTrips()) as Ok<List<TripPlan>>).value, isEmpty);
      },
    );

    test('Budget < Standard < Comfort for the same trip', () async {
      final stub = _fakeOpenMeteo();
      Future<int> totalFor(TripStyle s) async => (((await planner(stub)(
        input(style: s),
      )) as Ok<TripPlan>).value).budget.total;

      final b = await totalFor(TripStyle.budget);
      final s = await totalFor(TripStyle.standard);
      final c = await totalFor(TripStyle.comfort);
      expect(b, lessThan(s));
      expect(s, lessThan(c));
    });
  });

  group('END TO END · failures are handled gracefully', () {
    test('geocoding timeout → TimeoutFailure (no plan, no crash)', () async {
      final r = await planner(_fakeOpenMeteo(geocodingDown: true))(input());
      expect((r as Err<TripPlan>).failure, isA<TimeoutFailure>());
    });

    test('unknown city → CityNotFoundFailure naming it', () async {
      final r = await planner(_fakeOpenMeteo())(
        TripInput(
          source: 'Chennai',
          destination: 'Atlantis',
          startDate: inDays(3),
          endDate: inDays(5),
          style: TripStyle.budget,
        ),
      );
      final failure = (r as Err<TripPlan>).failure;
      expect(failure, isA<CityNotFoundFailure>());
      expect(failure.message, contains('Atlantis'));
    });

    test('weather API down: plan still works, forecast alone reports ServerFailure', () async {
      final stub = _fakeOpenMeteo(weatherDown: true);

      final plan = ((await planner(stub)(input())) as Ok<TripPlan>).value;
      expect(plan.budget.total, greaterThan(0));

      final forecast = await weather(stub)(
        lat: plan.destination.lat,
        lng: plan.destination.lng,
        start: plan.startDate,
        end: plan.endDate,
      );
      expect((forecast as Err<Forecast>).failure, isA<ServerFailure>());
    });

    test('trip further out than 16 days: plan works, forecast explains instead of failing', () async {
      final stub = _fakeOpenMeteo();
      final far = TripInput(
        source: 'Chennai',
        destination: 'Bengaluru',
        startDate: inDays(60),
        endDate: inDays(63),
        style: TripStyle.standard,
      );
      final plan = ((await planner(stub)(far)) as Ok<TripPlan>).value;

      final forecast = ((await weather(stub)(
        lat: plan.destination.lat,
        lng: plan.destination.lng,
        start: plan.startDate,
        end: plan.endDate,
      )) as Ok<Forecast>).value;
      expect(forecast.days, isEmpty);
      expect(forecast.note, isNotNull);
      expect(
        stub.adapter.requests.where((r) => r.path == ApiConstants.forecastUrl),
        isEmpty,
        reason: 'must not call the weather API for dates it cannot serve',
      );
    });
  });
}
