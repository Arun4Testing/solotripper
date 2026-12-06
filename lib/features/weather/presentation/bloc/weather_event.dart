part of 'weather_bloc.dart';

sealed class WeatherEvent extends Equatable {
  const WeatherEvent();
  @override
  List<Object?> get props => [];
}

final class WeatherRequested extends WeatherEvent {
  final double lat;
  final double lng;
  final DateTime start;
  final DateTime end;
  const WeatherRequested({
    required this.lat,
    required this.lng,
    required this.start,
    required this.end,
  });

  @override
  List<Object?> get props => [lat, lng, start, end];
}
