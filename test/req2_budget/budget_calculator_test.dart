import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/core/constants/app_constants.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/budget.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_style.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/budget_calculator.dart';

import '../helpers/fakes.dart';

// Two points exactly 1° of longitude apart on the equator:
// great-circle distance = 6371 km × π/180 = 111.19 km, so road distance = 144.55 km.
const _a = City(name: 'A', country: '', lat: 0, lng: 0);
const _b = City(name: 'B', country: '', lat: 0, lng: 1);

void main() {
  const calc = BudgetCalculator();

  Budget calcFor({
    City from = _a,
    City to = _b,
    int days = 3,
    TripStyle style = TripStyle.budget,
  }) =>
      calc.calculate(from: from, to: to, days: days, style: style);

  group('REQ 2 · distance (Haversine × road factor)', () {
    test('1° of longitude on the equator is about 111.19 km', () {
      expect(calc.haversineKm(0, 0, 0, 1), closeTo(111.19, 0.05));
    });

    test('Chennai → Bengaluru is about 290 km in a straight line', () {
      expect(calc.haversineKm(13.0827, 80.2707, 12.9716, 77.5946), closeTo(290, 5));
    });

    test('London → Paris is about 344 km', () {
      expect(calc.haversineKm(51.5074, -0.1278, 48.8566, 2.3522), closeTo(344, 4));
    });

    test('distance is symmetric', () {
      final ab = calc.haversineKm(13.0827, 80.2707, 12.9716, 77.5946);
      final ba = calc.haversineKm(12.9716, 77.5946, 13.0827, 80.2707);
      expect(ab, closeTo(ba, 1e-9));
    });

    test('same place → 0 km', () {
      expect(calc.haversineKm(10, 20, 10, 20), 0);
    });

    test('the budget distance is straight-line × the 1.3 road factor', () {
      expect(AppConstants.roadFactor, 1.3);
      expect(calcFor().distanceKm, 145); // 111.19 × 1.3 = 144.55 → 145
    });

    test('Chennai → Bengaluru road distance is about 377 km', () {
      final b = calcFor(from: chennai, to: bengaluru);
      expect(b.distanceKm, inInclusiveRange(370, 385));
    });
  });

  group('REQ 2 · split into Travel, Stay, Food and Local transport', () {
    test('Budget style, 3 days (exact figures)', () {
      final b = calcFor(style: TripStyle.budget, days: 3);
      expect(b.travel, 580); // 144.55 km × ₹2 × 2 (round trip) = 578 → ₹580
      expect(b.stay, 1600); // 2 nights × ₹800
      expect(b.food, 1200); // 3 days × ₹400
      expect(b.localTransport, 600); // 3 days × ₹200
      expect(b.total, 3980);
    });

    test('Standard style, 3 days (exact figures)', () {
      final b = calcFor(style: TripStyle.standard, days: 3);
      expect(b.travel, 1010); // 144.55 × 3.5 × 2 = 1011.9
      expect(b.stay, 4000); // 2 × 2000
      expect(b.food, 2400); // 3 × 800
      expect(b.localTransport, 1500); // 3 × 500
      expect(b.total, 8910);
    });

    test('Comfort style, 3 days (exact figures)', () {
      final b = calcFor(style: TripStyle.comfort, days: 3);
      expect(b.travel, 1730); // 144.55 × 6 × 2 = 1734.6
      expect(b.stay, 10000); // 2 × 5000
      expect(b.food, 5400); // 3 × 1800
      expect(b.localTransport, 3600); // 3 × 1200
      expect(b.total, 20730);
    });

    test('total is the sum of the four components', () {
      for (final style in TripStyle.values) {
        final b = calcFor(from: chennai, to: bengaluru, days: 4, style: style);
        expect(b.total, b.travel + b.stay + b.food + b.localTransport);
      }
    });

    test('the README worked example (4-day Budget trip, 400 km road) totals ₹6,400', () {
      // 400 km road / 1.3 ≈ 307.7 km straight ≈ 2.767° of longitude on the equator.
      const far = City(name: 'F', country: '', lat: 0, lng: 2.767);
      final b = calcFor(to: far, days: 4, style: TripStyle.budget);
      expect(b.distanceKm, 400);
      expect(b.travel, 1600);
      expect(b.stay, 2400); // 3 nights × 800
      expect(b.food, 1600);
      expect(b.localTransport, 800);
      expect(b.total, 6400);
    });
  });

  group('REQ 2 · based on distance, number of days and travel style', () {
    test('travel cost grows with distance', () {
      final near = calcFor(from: chennai, to: bengaluru);
      final far = calcFor(from: london, to: chennai);
      expect(far.travel, greaterThan(near.travel));
    });

    test('travel cost does not depend on the number of days', () {
      expect(calcFor(days: 2).travel, calcFor(days: 9).travel);
    });

    test('stay, food and local transport do not depend on distance', () {
      final near = calcFor(from: chennai, to: bengaluru, style: TripStyle.standard);
      final far = calcFor(from: london, to: chennai, style: TripStyle.standard);
      expect(far.stay, near.stay);
      expect(far.food, near.food);
      expect(far.localTransport, near.localTransport);
    });

    test('total strictly grows with every extra day', () {
      var previous = 0;
      for (var days = 1; days <= 10; days++) {
        final total = calcFor(from: chennai, to: bengaluru, days: days).total;
        expect(total, greaterThan(previous), reason: 'day $days');
        previous = total;
      }
    });

    test('Comfort > Standard > Budget for every component', () {
      final b = calcFor(from: chennai, to: bengaluru, style: TripStyle.budget);
      final s = calcFor(from: chennai, to: bengaluru, style: TripStyle.standard);
      final c = calcFor(from: chennai, to: bengaluru, style: TripStyle.comfort);

      for (final pick in <int Function(Budget)>[
        (x) => x.travel,
        (x) => x.stay,
        (x) => x.food,
        (x) => x.localTransport,
        (x) => x.total,
      ]) {
        expect(pick(s), greaterThan(pick(b)));
        expect(pick(c), greaterThan(pick(s)));
      }
    });

    test('going A → B costs the same as B → A', () {
      expect(
        calcFor(from: chennai, to: bengaluru).total,
        calcFor(from: bengaluru, to: chennai).total,
      );
    });
  });

  group('REQ 2 · edge cases and rounding', () {
    test('a one-day trip has no stay cost (0 nights)', () {
      expect(calcFor(days: 1, style: TripStyle.standard).stay, 0);
    });

    test('same city → no travel cost and 0 km', () {
      final b = calcFor(from: chennai, to: chennai);
      expect(b.travel, 0);
      expect(b.distanceKm, 0);
    });

    test('fewer than 1 day is rejected', () {
      expect(() => calcFor(days: 0), throwsArgumentError);
      expect(() => calcFor(days: -3), throwsArgumentError);
    });

    test('every component is rounded to the nearest ₹10', () {
      for (final style in TripStyle.values) {
        final b = calcFor(from: chennai, to: bengaluru, days: 7, style: style);
        for (final v in [b.travel, b.stay, b.food, b.localTransport, b.total]) {
          expect(v % 10, 0, reason: '$style → $v');
        }
      }
    });
  });

  group('REQ 2 · rates and uncertainty match what the README documents', () {
    test('rate table', () {
      final r = BudgetCalculator.rates;
      expect(r.keys, unorderedEquals(TripStyle.values));

      expect([r[TripStyle.budget]!.perKm, r[TripStyle.budget]!.stayPerNight,
          r[TripStyle.budget]!.foodPerDay, r[TripStyle.budget]!.localPerDay], [2.0, 800, 400, 200]);
      expect([r[TripStyle.standard]!.perKm, r[TripStyle.standard]!.stayPerNight,
          r[TripStyle.standard]!.foodPerDay, r[TripStyle.standard]!.localPerDay], [3.5, 2000, 800, 500]);
      expect([r[TripStyle.comfort]!.perKm, r[TripStyle.comfort]!.stayPerNight,
          r[TripStyle.comfort]!.foodPerDay, r[TripStyle.comfort]!.localPerDay], [6.0, 5000, 1800, 1200]);
    });

    test('uncertainty margin is ±15%', () {
      expect(BudgetCalculator.uncertaintyMargin, 0.15);
    });

    test('the three styles are Budget, Standard and Comfort', () {
      expect(TripStyle.values.map((s) => s.label), ['Budget', 'Standard', 'Comfort']);
    });
  });

  group('Budget entity', () {
    test('total adds the four components (distance is not money)', () {
      const b = Budget(distanceKm: 999, travel: 10, stay: 20, food: 30, localTransport: 40);
      expect(b.total, 100);
    });

    test('value equality', () {
      const x = Budget(distanceKm: 1, travel: 2, stay: 3, food: 4, localTransport: 5);
      const y = Budget(distanceKm: 1, travel: 2, stay: 3, food: 4, localTransport: 5);
      expect(x, y);
    });
  });
}
