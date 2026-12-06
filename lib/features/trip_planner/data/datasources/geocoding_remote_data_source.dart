import 'package:dio/dio.dart';
import 'package:solo_traveller_planner/core/constants/api_constants.dart';
import 'package:solo_traveller_planner/core/error/exceptions.dart';
import 'package:solo_traveller_planner/core/network/dio_client.dart';
import 'package:solo_traveller_planner/features/trip_planner/data/models/city_model.dart';

class GeocodingRemoteDataSource {
  final Dio _dio;
  GeocodingRemoteDataSource(this._dio);

  Future<CityModel> geocode(String name) async {
    try {
      final res = await _dio.get(
        ApiConstants.geocodingUrl,
        queryParameters: {
          'name': name,
          'count': 1,
          'language': 'en',
          'format': 'json',
        },
      );
      final results = (res.data as Map<String, dynamic>)['results'] as List?;
      if (results == null || results.isEmpty) throw CityNotFoundException(name);
      return CityModel.fromGeocoding(results.first as Map<String, dynamic>);
    } on DioException catch (e) {
      throw mapDioException(e);
    } on TypeError {
      throw ServerException(); // unexpected response shape
    }
  }

  /// Autocomplete lookup: up to [count] matching cities (empty list when none).
  Future<List<CityModel>> search(String query, {int count = 8}) async {
    try {
      final res = await _dio.get(
        ApiConstants.geocodingUrl,
        queryParameters: {
          'name': query,
          'count': count,
          'language': 'en',
          'format': 'json',
        },
      );
      final rows = (res.data as Map<String, dynamic>)['results'] as List? ?? [];
      return rows
          .whereType<Map<String, dynamic>>()
          .map(CityModel.fromGeocoding)
          .toList(growable: false);
    } on DioException catch (e) {
      throw mapDioException(e);
    } on TypeError {
      throw ServerException(); // unexpected response shape
    }
  }
}
