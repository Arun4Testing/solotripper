import 'package:solo_traveller_planner/core/network/guard.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:solo_traveller_planner/features/weather/domain/entities/weather_day.dart';
import 'package:solo_traveller_planner/features/weather/domain/repositories/weather_repository.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource _remote;
  WeatherRepositoryImpl(this._remote);

  @override
  Future<Result<List<WeatherDay>>> getDailyForecast({
    required double lat,
    required double lng,
    required DateTime start,
    required DateTime end,
  }) => guardCall<List<WeatherDay>>(
    () => _remote.getDailyForecast(lat: lat, lng: lng, start: start, end: end),
  );
}
