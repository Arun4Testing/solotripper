import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/trip_links.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/trip_text.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/trip_actions/trip_actions_bloc.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeLauncher launcher;
  late TripActionsBloc bloc;
  late TripPlan plan;

  setUp(() {
    launcher = FakeLauncher();
    bloc = TripActionsBloc(launcher);
    plan = samplePlan(start: DateTime(2026, 12, 10), end: DateTime(2026, 12, 12));
  });
  tearDown(() => bloc.close());

  Future<void> send(TripAction a, {String? weather}) async {
    bloc.add(TripActionRequested(a, plan, weatherSummary: weather));
    await pumpEventQueue();
  }

  group('REQ 3 · each button opens the right external app', () {
    test('Maps opens the Google Maps URL for the destination', () async {
      await send(TripAction.maps);
      expect(launcher.opened, [TripLinks.maps(plan)]);
    });

    test('Flights opens the flight search', () async {
      await send(TripAction.flights);
      expect(launcher.opened, [TripLinks.flights(plan)]);
    });

    test('Trains opens the train search', () async {
      await send(TripAction.trains);
      expect(launcher.opened, [TripLinks.trains(plan)]);
    });

    test('Hotels opens the hotel search', () async {
      await send(TripAction.hotels);
      expect(launcher.opened, [TripLinks.hotels(plan)]);
    });

    test('WhatsApp opens wa.me with the plan text (including weather when known)', () async {
      await send(TripAction.whatsapp, weather: '18–27°C');

      expect(launcher.opened, hasLength(1));
      final uri = launcher.opened.single;
      expect(uri.host, 'wa.me');
      expect(uri.queryParameters['text'], buildShareText(plan, weatherSummary: '18–27°C'));
      expect(uri.queryParameters['text'], contains('Weather: 18–27°C'));
      expect(launcher.shared, isEmpty);
    });

    test('Share uses the system share sheet with the plan text', () async {
      await send(TripAction.share);

      expect(launcher.shared, [buildShareText(plan)]);
      expect(launcher.opened, isEmpty, reason: 'share must not launch a URL');
    });

    test('WhatsApp text omits weather when it is not loaded yet', () async {
      await send(TripAction.whatsapp);
      expect(launcher.opened.single.queryParameters['text'], isNot(contains('Weather')));
    });
  });

  group('REQ 3 · failure handling when an app cannot be opened', () {
    test('success leaves the state clean', () async {
      await send(TripAction.maps);
      expect(bloc.state.error, isNull);
      expect(bloc.state.stamp, 0);
    });

    test('a failed launch reports the message', () async {
      launcher.openResult = const Err<void>(LaunchFailure());
      await send(TripAction.hotels);

      expect(bloc.state.error, const LaunchFailure().message);
      expect(bloc.state.stamp, 1);
    });

    test('the same failure twice still notifies listeners (stamp increments)', () async {
      launcher.openResult = const Err<void>(LaunchFailure());
      await send(TripAction.flights);
      await send(TripAction.flights);
      expect(bloc.state.stamp, 2);
    });

    test('a failed share sheet is reported too', () async {
      launcher.shareResult = const Err<void>(LaunchFailure());
      await send(TripAction.share);
      expect(bloc.state.error, isNotNull);
    });
  });
}
