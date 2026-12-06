class NetworkException implements Exception {}

class ApiTimeoutException implements Exception {}

class CityNotFoundException implements Exception {
  final String city;
  CityNotFoundException(this.city);
}

class ServerException implements Exception {
  final int? statusCode;
  ServerException([this.statusCode]);
}

class CacheException implements Exception {}
