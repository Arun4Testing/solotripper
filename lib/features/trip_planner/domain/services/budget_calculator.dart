import 'dart:math';

import 'package:solo_traveller_planner/core/constants/app_constants.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/budget.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_style.dart';

class StyleRates {
  final double perKm;
  final int stayPerNight;
  final int foodPerDay;
  final int localPerDay;

  const StyleRates(
    this.perKm,
    this.stayPerNight,
    this.foodPerDay,
    this.localPerDay,
  );
}

class BudgetCalculator {
  const BudgetCalculator();

  /// Uncertainty margin for estimated travel expenses.
  static const double uncertaintyMargin = 0.15;

  /// Rates are estimated per person in Indian Rupees.
  static const Map<TripStyle, StyleRates> rates = {
    TripStyle.budget: StyleRates(2.0, 800, 400, 200),
    TripStyle.standard: StyleRates(3.5, 2000, 800, 500),
    TripStyle.comfort: StyleRates(6.0, 5000, 1800, 1200),
  };

  /// Calculates the estimated trip budget.
  ///
  /// Distance is calculated using the Haversine formula and
  /// adjusted using the road factor.
  ///
  /// Travel cost includes a round trip.
  Budget calculate({
    required City from,
    required City to,
    required int days,
    required TripStyle style,
  }) {
    if (days < 1) {
      throw ArgumentError.value(days, 'days', 'Must be at least 1');
    }

    final rate = rates[style]!;

    // Straight-line distance adjusted for road/rail routes.
    final straightLineKm = haversineKm(from.lat, from.lng, to.lat, to.lng);

    final distanceKm = straightLineKm * AppConstants.roadFactor;

    // Trip includes departure and return.
    final nights = max(days - 1, 0);

    // Round-trip travel cost.
    final travelCost = distanceKm * rate.perKm * 2;

    // Accommodation cost.
    final stayCost = nights * rate.stayPerNight;

    // Food cost for every trip day.
    final foodCost = days * rate.foodPerDay;

    // Local transportation cost for every trip day.
    final localTransportCost = days * rate.localPerDay;

    return Budget(
      distanceKm: distanceKm.round(),
      travel: _roundToNearest10(travelCost),
      stay: _roundToNearest10(stayCost),
      food: _roundToNearest10(foodCost),
      localTransport: _roundToNearest10(localTransportCost),
    );
  }

  /// Calculates the great-circle distance between two coordinates.
  double haversineKm(double lat1, double lng1, double lat2, double lng2) {
    const earthRadiusKm = 6371.0;

    final dLat = _rad(lat2 - lat1);
    final dLng = _rad(lng2 - lng1);

    final a =
        pow(sin(dLat / 2), 2) +
        cos(_rad(lat1)) * cos(_rad(lat2)) * pow(sin(dLng / 2), 2);

    return 2 * earthRadiusKm * asin(sqrt(a));
  }

  double _rad(double degrees) => degrees * pi / 180;

  /// Rounds an amount to the nearest ₹10.
  int _roundToNearest10(num value) {
    return ((value / 10).round()) * 10;
  }
}
