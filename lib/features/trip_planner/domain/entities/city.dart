import 'package:equatable/equatable.dart';

class City extends Equatable {
  final String name;
  final String country;
  final double lat;
  final double lng;

  const City({
    required this.name,
    required this.country,
    required this.lat,
    required this.lng,
  });

  String get label => country.isEmpty ? name : '$name, $country';

  @override
  List<Object?> get props => [name, country, lat, lng];
}
