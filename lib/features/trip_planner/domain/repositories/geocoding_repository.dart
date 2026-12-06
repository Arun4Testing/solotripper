import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';

abstract class GeocodingRepository {
  /// Best single match for [name] (used when planning a trip).
  Future<Result<City>> geocode(String name);

  /// Several matches for [query] (used by the autocomplete fields).
  Future<Result<List<City>>> search(String query);
}
