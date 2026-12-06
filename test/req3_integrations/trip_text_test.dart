import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/core/constants/app_constants.dart';
import 'package:solo_traveller_planner/core/utils/formatters.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/trip_text.dart';

import '../helpers/fakes.dart';

void main() {
  final plan = samplePlan(
    start: DateTime(2026, 12, 10),
    end: DateTime(2026, 12, 12),
  );

  group('REQ 3 · the shared trip plan text (WhatsApp / share sheet)', () {
    final text = buildShareText(plan);

    test('names the route', () {
      expect(text, contains('Chennai → Bengaluru'));
    });

    test('shows dates, number of days and travel style', () {
      expect(text, contains('10 Dec 2026'));
      expect(text, contains('12 Dec 2026'));
      expect(text, contains('3 days'));
      expect(text, contains('Standard'));
    });

    test('contains the total and all four budget parts', () {
      final b = plan.budget;
      expect(text, contains(inr(b.total)));
      expect(text, contains('Travel: ${inr(b.travel)}'));
      expect(text, contains('Stay: ${inr(b.stay)}'));
      expect(text, contains('Food: ${inr(b.food)}'));
      expect(text, contains('Local transport: ${inr(b.localTransport)}'));
    });

    test('has no weather line when no forecast is available', () {
      expect(text, isNot(contains('Weather')));
    });

    test('adds the weather line when a summary is provided', () {
      final withWeather = buildShareText(plan, weatherSummary: '18–27°C');
      expect(withWeather, contains('Weather: 18–27°C'));
    });

    test('is signed with the app name', () {
      expect(text.trimRight(), endsWith('Planned with ${AppConstants.appName}'));
    });
  });
}
