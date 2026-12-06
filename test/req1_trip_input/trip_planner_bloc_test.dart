import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_input.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_style.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/budget_calculator.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/usecases/generate_trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/trip_planner/trip_planner_bloc.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeGeocodingRepository geo;
  late TripPlannerBloc bloc;

  setUp(() {
    geo = FakeGeocodingRepository({'chennai': chennai, 'bengaluru': bengaluru});
    bloc = TripPlannerBloc(GenerateTripPlan(geo, const BudgetCalculator()));
  });
  tearDown(() => bloc.close());

  TripInput input({String dst = 'Bengaluru', DateTime? end}) => TripInput(
        source: 'Chennai',
        destination: dst,
        startDate: inDays(2),
        endDate: end ?? inDays(4),
        style: TripStyle.standard,
      );

  group('REQ 1 · TripPlannerBloc', () {
    test('starts in the initial state', () {
      expect(bloc.state, isA<TripPlannerInitial>());
    });

    test('valid input: Loading → Success(plan)', () async {
      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<TripPlannerLoading>(),
          isA<TripPlannerSuccess>()
              .having((s) => s.plan.destination, 'destination', bengaluru)
              .having((s) => s.plan.budget.total, 'budget total', greaterThan(0)),
        ]),
      );
      bloc.add(PlanTripSubmitted(input()));
      await expectation;
    });

    test('validation error: Loading → Failure(message)', () async {
      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<TripPlannerLoading>(),
          isA<TripPlannerFailure>().having((s) => s.message, 'message', contains('Return')),
        ]),
      );
      bloc.add(PlanTripSubmitted(input(end: inDays(1))));
      await expectation;
    });

    test('unknown city: Loading → Failure naming the city', () async {
      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<TripPlannerLoading>(),
          isA<TripPlannerFailure>().having((s) => s.message, 'message', contains('Atlantis')),
        ]),
      );
      bloc.add(PlanTripSubmitted(input(dst: 'Atlantis')));
      await expectation;
    });

    test('can plan again after a failure', () async {
      bloc.add(PlanTripSubmitted(input(dst: 'Atlantis')));
      await bloc.stream.firstWhere((s) => s is TripPlannerFailure);

      bloc.add(PlanTripSubmitted(input()));
      final next = await bloc.stream.firstWhere((s) => s is TripPlannerSuccess);
      expect(next, isA<TripPlannerSuccess>());
    });
  });
}
