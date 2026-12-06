import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/usecases/search_cities.dart';

enum CityField { source, destination }

/// Debounces autocomplete lookups and drops stale responses, per field.
/// The widget only calls [search]; no networking lives in the page.
class CitySearchController {
  final SearchCities _searchCities;
  final Duration debounce;

  CitySearchController(
    this._searchCities, {
    this.debounce = const Duration(milliseconds: 300),
  });

  final Map<CityField, int> _tokens = {
    CityField.source: 0,
    CityField.destination: 0,
  };

  Future<Iterable<City>> search(String query, CityField field) async {
    final token = _tokens[field] = _tokens[field]! + 1;
    if (query.trim().length < SearchCities.minQueryLength) return const [];

    await Future<void>.delayed(debounce);
    if (token != _tokens[field]) return const [];

    final result = await _searchCities(query);
    if (token != _tokens[field]) return const [];

    final Iterable<City> cities = switch (result) {
      Ok(:final value) => value,
      Err() => const <City>[],
    };
    return cities;
  }
}
