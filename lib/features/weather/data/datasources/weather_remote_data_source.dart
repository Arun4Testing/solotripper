import 'package:dio/dio.dart';
import 'package:solo_traveller_planner/core/constants/api_constants.dart';
import 'package:solo_traveller_planner/core/error/exceptions.dart';
import 'package:solo_traveller_planner/core/network/dio_client.dart';
import 'package:solo_traveller_planner/core/utils/formatters.dart';
import 'package:solo_traveller_planner/features/weather/data/models/weather_day_model.dart';

class WeatherRemoteDataSource {
  final Dio _dio;
  WeatherRemoteDataSource(this._dio);

  Future<List<WeatherDayModel>> getDailyForecast({
    required double lat,
    required double lng,
    required DateTime start,
    required DateTime end,
  }) async {
    try {
      final res = await _dio.get(
        ApiConstants.forecastUrl,
        queryParameters: {
          'latitude': lat,
          'longitude': lng,
          'daily':
              'weather_code,temperature_2m_max,temperature_2m_min,'
              'precipitation_probability_max',
          'timezone': 'auto',
          'start_date': fmtIso(start),
          'end_date': fmtIso(end),
        },
      );
      final daily =
          (res.data as Map<String, dynamic>)['daily'] as Map<String, dynamic>;
      return WeatherDayModel.fromDaily(daily);
    } on DioException catch (e) {
      throw mapDioException(e);
    } on TypeError {
      throw ServerException(); // unexpected response shape
    }
  }
}
