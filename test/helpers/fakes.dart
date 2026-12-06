
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/core/services/external_launcher.dart';
import 'package:solo_traveller_planner/features/saved_trips/domain/repositories/saved_trips_repository.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_style.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/repositories/current_location_repository.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/repositories/geocoding_repository.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/budget_calculator.dart';
import 'package:solo_traveller_planner/features/weather/domain/entities/weather_day.dart';
import 'package:solo_traveller_planner/features/weather/domain/repositories/weather_repository.dart';

// ───────────────────────── sample data ─────────────────────────

const chennai = City(name: 'Chennai', country: 'India', lat: 13.0827, lng: 80.2707);
const bengaluru = City(name: 'Bengaluru', country: 'India', lat: 12.9716, lng: 77.5946);
const london = City(name: 'London', country: 'United Kingdom', lat: 51.5074, lng: -0.1278);
const paris = City(name: 'Paris', country: 'France', lat: 48.8566, lng: 2.3522);

/// Local midnight [n] calendar days from today (0 = today). DST-safe.
DateTime inDays(int n) {
  final t = DateTime.now();
  return DateTime(t.year, t.month, t.day + n);
}

TripPlan samplePlan({
  String id = 'plan-1',
  City source = chennai,
  City destination = bengaluru,
  DateTime? start,
  DateTime? end,
  TripStyle style = TripStyle.standard,
}) {
  final s = start ?? inDays(3);
  final e = end ?? inDays(5);
  return TripPlan(
    id: id,
    source: source,
    destination: destination,
    startDate: s,
    endDate: e,
    style: style,
    budget: const BudgetCalculator().calculate(
      from: source,
      to: destination,
      days: e.difference(s).inDays + 1,
      style: style,
    ),
    createdAt: DateTime(2026, 12, 1, 10, 30),
  );
}

// ───────────────────────── fakes ─────────────────────────

class FakeGeocodingRepository implements GeocodingRepository {
  FakeGeocodingRepository(this.cities, {this.failure});

  final Map<String, City> cities;
  Failure? failure;
  final List<String> geocodeCalls = [];
  final List<String> searchCalls = [];

  @override
  Future<Result<City>> geocode(String name) async {
    geocodeCalls.add(name);
    if (failure != null) return Err<City>(failure!);
    final city = cities[name.trim().toLowerCase()];
    return city == null ? Err<City>(CityNotFoundFailure(name)) : Ok<City>(city);
  }

  @override
  Future<Result<List<City>>> search(String query) async {
    searchCalls.add(query);
    if (failure != null) return Err<List<City>>(failure!);
    final q = query.toLowerCase();
    return Ok<List<City>>(
      cities.values.where((c) => c.name.toLowerCase().contains(q)).toList(),
    );
  }
}

class FakeWeatherRepository implements WeatherRepository {
  /// When null, a plausible forecast covering [start]..[end] is generated.
  Result<List<WeatherDay>>? result;
  int calls = 0;
  double? lastLat;
  double? lastLng;
  DateTime? lastStart;
  DateTime? lastEnd;

  @override
  Future<Result<List<WeatherDay>>> getDailyForecast({
    required double lat,
    required double lng,
    required DateTime start,
    required DateTime end,
  }) async {
    calls++;
    lastLat = lat;
    lastLng = lng;
    lastStart = start;
    lastEnd = end;
    return result ??
        Ok<List<WeatherDay>>(
          List.generate(
            end.difference(start).inDays + 1,
            (i) => WeatherDay(
              date: DateTime(start.year, start.month, start.day + i),
              code: 0,
              maxTemp: 30.0 + i,
              minTemp: 20.0 + i,
              rainChance: 10,
            ),
          ),
        );
  }
}

/// Records what would have been opened/shared instead of touching the OS.
class FakeLauncher extends ExternalLauncher {
  final List<Uri> opened = [];
  final List<String> shared = [];
  Result<void> openResult = const Ok<void>(null);
  Result<void> shareResult = const Ok<void>(null);

  @override
  Future<Result<void>> open(Uri uri) async {
    opened.add(uri);
    return openResult;
  }

  @override
  Future<Result<void>> share(String text) async {
    shared.add(text);
    return shareResult;
  }
}

class FakeSavedTripsRepository implements SavedTripsRepository {
  FakeSavedTripsRepository([List<TripPlan>? initial]) : trips = [...?initial];

  final List<TripPlan> trips;
  bool failGet = false;
  bool failSave = false;
  bool failDelete = false;

  @override
  Future<Result<List<TripPlan>>> getTrips() async => failGet
      ? const Err<List<TripPlan>>(CacheFailure())
      : Ok<List<TripPlan>>(List.of(trips));

  @override
  Future<Result<void>> saveTrip(TripPlan plan) async {
    if (failSave) return const Err<void>(CacheFailure());
    trips
      ..removeWhere((t) => t.id == plan.id)
      ..insert(0, plan);
    return const Ok<void>(null);
  }

  @override
  Future<Result<void>> deleteTrip(String id) async {
    if (failDelete) return const Err<void>(CacheFailure());
    trips.removeWhere((t) => t.id == id);
    return const Ok<void>(null);
  }
}

class FakeCurrentLocationRepository implements CurrentLocationRepository {
  FakeCurrentLocationRepository(this.handler);

  final Future<Result<String>> Function() handler;
  int calls = 0;

  @override
  Future<Result<String>> currentPlaceLabel() {
    calls++;
    return handler();
  }
}
