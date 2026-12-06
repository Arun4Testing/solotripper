import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/weather/domain/entities/weather_day.dart';

abstract class WeatherRepository {
  Future<Result<List<WeatherDay>>> getDailyForecast({
    required double lat,
    required double lng,
    required DateTime start,
    required DateTime end,
  });
}
