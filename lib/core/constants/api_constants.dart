class ApiConstants {
  ApiConstants._();

  static const geocodingUrl = 'https://geocoding-api.open-meteo.com/v1/search';
  static const forecastUrl = 'https://api.open-meteo.com/v1/forecast';
  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 10);
}
