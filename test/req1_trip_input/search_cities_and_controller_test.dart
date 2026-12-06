import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/usecases/search_cities.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/controllers/city_search_controller.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeGeocodingRepository geo;

  setUp(() {
    geo = FakeGeocodingRepository({
      'chennai': chennai,
      'bengaluru': bengaluru,
      'london': london,
    });
  });

  group('REQ 1 · city autocomplete (SearchCities)', () {
    test('queries shorter than 2 characters do not hit the API', () async {
      final r = await SearchCities(geo)(' c ');
      expect((r as Ok<List<City>>).value, isEmpty);
      expect(geo.searchCalls, isEmpty);
    });

    test('trims the query and returns matches', () async {
      final r = await SearchCities(geo)('  chen ');
      expect((r as Ok<List<City>>).value, [chennai]);
      expect(geo.searchCalls, ['chen']);
    });

    test('API failure is passed through', () async {
      geo.failure = const NetworkFailure();
      final r = await SearchCities(geo)('chen');
      expect((r as Err<List<City>>).failure, isA<NetworkFailure>());
    });
  });

  group('REQ 1 · CitySearchController (debounce, stale responses)', () {
    late CitySearchController controller;

    setUp(() {
      controller = CitySearchController(
        SearchCities(geo),
        debounce: const Duration(milliseconds: 10),
      );
    });

    test('short queries return nothing and skip the API', () async {
      expect(await controller.search('c', CityField.source), isEmpty);
      expect(geo.searchCalls, isEmpty);
    });

    test('returns suggestions for a valid query', () async {
      final r = await controller.search('chen', CityField.source);
      expect(r.toList(), [chennai]);
    });

    test('a newer keystroke in the same field cancels the older lookup', () async {
      final first = controller.search('che', CityField.source);
      final second = controller.search('chen', CityField.source);

      expect(await first, isEmpty); // stale: dropped
      expect((await second).toList(), [chennai]);
      expect(geo.searchCalls, ['chen']); // only one API call made
    });

    test('source and destination fields do not cancel each other', () async {
      final a = controller.search('chen', CityField.source);
      final b = controller.search('beng', CityField.destination);

      expect((await a).toList(), [chennai]);
      expect((await b).toList(), [bengaluru]);
    });

    test('an API failure yields an empty list instead of throwing', () async {
      geo.failure = const ServerFailure();
      expect(await controller.search('chen', CityField.source), isEmpty);
    });
  });
}
