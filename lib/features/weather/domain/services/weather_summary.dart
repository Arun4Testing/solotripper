import 'dart:math';

import 'package:solo_traveller_planner/features/weather/domain/entities/weather_day.dart';

/// e.g. "18–27°C", or null when there is no forecast.
String? weatherSummary(List<WeatherDay> days) {
  if (days.isEmpty) return null;
  final lo = days.map((d) => d.minTemp).reduce(min).round();
  final hi = days.map((d) => d.maxTemp).reduce(max).round();
  return '$lo–$hi°C';
}
