import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/repositories/geocoding_repository.dart';

/// City suggestions for the autocomplete fields.
class SearchCities {
  static const minQueryLength = 2;

  final GeocodingRepository _geocoding;
  SearchCities(this._geocoding);

  Future<Result<List<City>>> call(String query) async {
    final text = query.trim();
    if (text.length < minQueryLength) return Ok(const <City>[]);
    return _geocoding.search(text);
  }
}
