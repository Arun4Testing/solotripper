import 'package:solo_traveller_planner/features/weather/domain/entities/weather_day.dart';

class WeatherDayModel extends WeatherDay {
  const WeatherDayModel({
    required super.date,
    required super.code,
    required super.maxTemp,
    required super.minTemp,
    super.rainChance,
  });

  /// Parses Open-Meteo's column-style `daily` object into one model per day.
  static List<WeatherDayModel> fromDaily(Map<String, dynamic> daily) {
    final times = daily['time'] as List;
    final codes = daily['weather_code'] as List;
    final maxT = daily['temperature_2m_max'] as List;
    final minT = daily['temperature_2m_min'] as List;
    final rain = daily['precipitation_probability_max'] as List;

    return List.generate(
      times.length,
      (i) => WeatherDayModel(
        date: DateTime.parse(times[i] as String),
        code: (codes[i] as num?)?.toInt() ?? 0,
        maxTemp: (maxT[i] as num).toDouble(),
        minTemp: (minT[i] as num).toDouble(),
        rainChance: (rain[i] as num?)?.toInt(),
      ),
    );
  }
}
