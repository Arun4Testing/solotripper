import 'package:solo_traveller_planner/features/trip_planner/domain/entities/budget.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_style.dart';

/// JSON (de)serialisation of a [TripPlan] for local storage.
class SavedTripModel extends TripPlan {
  const SavedTripModel({
    required super.id,
    required super.source,
    required super.destination,
    required super.startDate,
    required super.endDate,
    required super.style,
    required super.budget,
    required super.createdAt,
  });

  factory SavedTripModel.fromEntity(TripPlan p) => SavedTripModel(
    id: p.id,
    source: p.source,
    destination: p.destination,
    startDate: p.startDate,
    endDate: p.endDate,
    style: p.style,
    budget: p.budget,
    createdAt: p.createdAt,
  );

  factory SavedTripModel.fromJson(Map<String, dynamic> j) {
    final b = j['budget'] as Map<String, dynamic>;
    return SavedTripModel(
      id: j['id'] as String,
      source: _cityFromJson(j['source'] as Map<String, dynamic>),
      destination: _cityFromJson(j['destination'] as Map<String, dynamic>),
      startDate: DateTime.parse(j['startDate'] as String),
      endDate: DateTime.parse(j['endDate'] as String),
      style: TripStyle.values.byName(j['style'] as String),
      budget: Budget(
        distanceKm: b['distanceKm'] as int,
        travel: b['travel'] as int,
        stay: b['stay'] as int,
        food: b['food'] as int,
        localTransport: b['localTransport'] as int,
      ),
      createdAt: DateTime.parse(j['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'source': _cityToJson(source),
    'destination': _cityToJson(destination),
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'style': style.name,
    'budget': {
      'distanceKm': budget.distanceKm,
      'travel': budget.travel,
      'stay': budget.stay,
      'food': budget.food,
      'localTransport': budget.localTransport,
    },
    'createdAt': createdAt.toIso8601String(),
  };

  static City _cityFromJson(Map<String, dynamic> j) => City(
    name: j['name'] as String,
    country: j['country'] as String,
    lat: (j['lat'] as num).toDouble(),
    lng: (j['lng'] as num).toDouble(),
  );

  static Map<String, dynamic> _cityToJson(City c) => {
    'name': c.name,
    'country': c.country,
    'lat': c.lat,
    'lng': c.lng,
  };
}
