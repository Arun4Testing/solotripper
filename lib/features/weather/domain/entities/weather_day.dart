import 'package:equatable/equatable.dart';

class WeatherDay extends Equatable {
  final DateTime date;
  final int code; // WMO weather code
  final double maxTemp;
  final double minTemp;
  final int? rainChance;

  const WeatherDay({
    required this.date,
    required this.code,
    required this.maxTemp,
    required this.minTemp,
    this.rainChance,
  });

  @override
  List<Object?> get props => [date, code, maxTemp, minTemp, rainChance];
}
