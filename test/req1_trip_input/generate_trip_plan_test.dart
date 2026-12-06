import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_input.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_style.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/budget_calculator.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/usecases/generate_trip_plan.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeGeocodingRepository geo;
  late GenerateTripPlan usecase;

  setUp(() {
    geo = FakeGeocodingRepository({'chennai': chennai, 'bengaluru': bengaluru});
    usecase = GenerateTripPlan(geo, const BudgetCalculator());
  });

  TripInput input({
    String src = 'Chennai',
    String dst = 'Bengaluru',
    DateTime? start,
    DateTime? end,
    TripStyle style = TripStyle.standard,
  }) =>
      TripInput(
        source: src,
        destination: dst,
        startDate: start ?? inDays(3),
        endDate: end ?? inDays(5),
        style: style,
      );

  Failure failureOf(Result<TripPlan> r) => (r as Err<TripPlan>).failure;

  group('REQ 1 · user enters only source, destination, dates and style', () {
    test('builds a complete plan from just those four inputs', () async {
      final r = await usecase(input(style: TripStyle.comfort));

      expect(r, isA<Ok<TripPlan>>());
      final plan = (r as Ok<TripPlan>).value;
      expect(plan.source, chennai);
      expect(plan.destination, bengaluru);
      expect(plan.startDate, inDays(3));
      expect(plan.endDate, inDays(5));
      expect(plan.style, TripStyle.comfort);
      expect(plan.id, isNotEmpty);
    });

    test('city coordinates come from the geocoding API, not from the user', () async {
      await usecase(input());
      expect(geo.geocodeCalls, unorderedEquals(['Chennai', 'Bengaluru']));
    });

    test('trims whitespace and ignores letter case when resolving cities', () async {
      final r = await usecase(input(src: '  CHENNAI ', dst: ' bengaluru'));
      expect(r, isA<Ok<TripPlan>>());
      expect(geo.geocodeCalls, unorderedEquals(['CHENNAI', 'bengaluru']));
    });

    test('a one-day trip (start == end) is valid: 1 day, 0 nights', () async {
      final plan = (await usecase(input(start: inDays(2), end: inDays(2))) as Ok<TripPlan>).value;
      expect(plan.days, 1);
      expect(plan.nights, 0);
    });

    test('starting today is allowed', () async {
      final r = await usecase(input(start: inDays(0), end: inDays(1)));
      expect(r, isA<Ok<TripPlan>>());
    });

    test('day count includes both the start and the end day', () async {
      final plan = (await usecase(input(start: inDays(1), end: inDays(4))) as Ok<TripPlan>).value;
      expect(plan.days, 4);
      expect(plan.nights, 3);
    });

    test('the plan includes the budget for these cities, days and style', () async {
      final plan = (await usecase(input(style: TripStyle.budget)) as Ok<TripPlan>).value;
      final expected = const BudgetCalculator().calculate(
        from: chennai,
        to: bengaluru,
        days: 3,
        style: TripStyle.budget,
      );
      expect(plan.budget, expected);
    });

    test('every generated plan gets a different id', () async {
      final a = (await usecase(input()) as Ok<TripPlan>).value;
      await Future<void>.delayed(const Duration(milliseconds: 2));
      final b = (await usecase(input()) as Ok<TripPlan>).value;
      expect(a.id, isNot(b.id));
    });
  });

  group('REQ 1 · validation (no API call is wasted on bad input)', () {
    test('empty source is rejected', () async {
      final r = await usecase(input(src: ''));
      expect(failureOf(r), isA<ValidationFailure>());
      expect(geo.geocodeCalls, isEmpty);
    });

    test('empty destination is rejected', () async {
      final r = await usecase(input(dst: ''));
      expect(failureOf(r), isA<ValidationFailure>());
      expect(geo.geocodeCalls, isEmpty);
    });

    test('whitespace-only cities are rejected', () async {
      expect(failureOf(await usecase(input(src: '   '))), isA<ValidationFailure>());
      expect(failureOf(await usecase(input(dst: '\t '))), isA<ValidationFailure>());
    });

    test('same source and destination is rejected (case and spaces ignored)', () async {
      final r = await usecase(input(src: 'Chennai', dst: '  chennai '));
      expect(failureOf(r), isA<ValidationFailure>());
      expect(failureOf(r).message, contains('different'));
      expect(geo.geocodeCalls, isEmpty);
    });

    test('return date before start date is rejected', () async {
      final r = await usecase(input(start: inDays(5), end: inDays(3)));
      expect(failureOf(r), isA<ValidationFailure>());
      expect(failureOf(r).message.toLowerCase(), contains('return'));
      expect(geo.geocodeCalls, isEmpty);
    });

    test('a start date in the past is rejected', () async {
      final r = await usecase(input(start: inDays(-1), end: inDays(2)));
      expect(failureOf(r), isA<ValidationFailure>());
      expect(failureOf(r).message.toLowerCase(), contains('past'));
      expect(geo.geocodeCalls, isEmpty);
    });
  });

  group('REQ 1 · external API failures surface as typed failures', () {
    test('unknown destination → CityNotFoundFailure naming the city', () async {
      final f = failureOf(await usecase(input(dst: 'Atlantis')));
      expect(f, isA<CityNotFoundFailure>());
      expect(f.message, contains('Atlantis'));
    });

    test('unknown source → CityNotFoundFailure naming the city', () async {
      final f = failureOf(await usecase(input(src: 'Nowhereville')));
      expect(f, isA<CityNotFoundFailure>());
      expect(f.message, contains('Nowhereville'));
    });

    test('when both are unknown the source is reported first', () async {
      final f = failureOf(await usecase(input(src: 'Nowhereville', dst: 'Atlantis')));
      expect(f.message, contains('Nowhereville'));
    });

    test('no internet → NetworkFailure is passed through unchanged', () async {
      geo.failure = const NetworkFailure();
      expect(failureOf(await usecase(input())), isA<NetworkFailure>());
    });

    test('timeout → TimeoutFailure is passed through unchanged', () async {
      geo.failure = const TimeoutFailure();
      expect(failureOf(await usecase(input())), isA<TimeoutFailure>());
    });
  });
}
