part of 'weather_bloc.dart';

sealed class WeatherState extends Equatable {
  const WeatherState();
  @override
  List<Object?> get props => [];
}

final class WeatherInitial extends WeatherState {
  const WeatherInitial();
}

final class WeatherLoading extends WeatherState {
  const WeatherLoading();
}

final class WeatherLoaded extends WeatherState {
  final Forecast forecast;
  const WeatherLoaded(this.forecast);
  @override
  List<Object?> get props => [forecast];
}

final class WeatherFailure extends WeatherState {
  final String message;
  const WeatherFailure(this.message);
  @override
  List<Object?> get props => [message];
}
