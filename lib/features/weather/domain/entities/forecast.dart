import 'package:equatable/equatable.dart';
import 'package:solo_traveller_planner/features/weather/domain/entities/weather_day.dart';

class Forecast extends Equatable {
  final List<WeatherDay> days;

  /// Explains gaps, e.g. dates beyond the 16-day forecast window.
  final String? note;
  const Forecast({required this.days, this.note});

  @override
  List<Object?> get props => [days, note];
}
