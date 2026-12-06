import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';

/// Thrown for problems the user can act on (GPS off, permission denied).
class LocationException implements Exception {
  final String message;
  const LocationException(this.message);

  @override
  String toString() => message;
}

/// Device GPS + Nominatim reverse geocoding.
class CurrentLocationDataSource {
  final Dio _dio;
  CurrentLocationDataSource(this._dio);

  static const _reverseUrl = 'https://nominatim.openstreetmap.org/reverse';

  /// Returns a readable label such as "Chennai, India".
  Future<String> currentPlaceLabel() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException('Please enable location services.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationException('Location permission was not granted.');
    }

    final position = await Geolocator.getCurrentPosition();
    final response = await _dio.get(
      _reverseUrl,
      queryParameters: {
        'lat': position.latitude,
        'lon': position.longitude,
        'format': 'jsonv2',
        'zoom': 10,
      },
      options: Options(headers: {'User-Agent': 'SoloTravellerPlanner/1.0'}),
    );

    final data = response.data as Map<String, dynamic>;
    final address = data['address'] as Map<String, dynamic>? ?? {};
    final place =
        (address['city'] ??
                address['town'] ??
                address['village'] ??
                address['suburb'] ??
                address['county'] ??
                data['name'] ??
                'Current location')
            .toString();
    final country = (address['country'] ?? '').toString();
    return country.isEmpty ? place : '$place, $country';
  }
}
