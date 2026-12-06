import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';

class CityModel extends City {
  const CityModel({
    required super.name,
    required super.country,
    required super.lat,
    required super.lng,
  });

  /// From an Open-Meteo geocoding `results[i]` object.
  factory CityModel.fromGeocoding(Map<String, dynamic> j) => CityModel(
    name: j['name'] as String,
    country: (j['country'] as String?) ?? '',
    lat: (j['latitude'] as num).toDouble(),
    lng: (j['longitude'] as num).toDouble(),
  );
}
