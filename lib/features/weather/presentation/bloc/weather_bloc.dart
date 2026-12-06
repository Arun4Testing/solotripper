import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/weather/domain/entities/forecast.dart';
import 'package:solo_traveller_planner/features/weather/domain/usecases/get_forecast.dart';

part 'weather_event.dart';
part 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final GetForecast _getForecast;

  WeatherBloc(this._getForecast) : super(const WeatherInitial()) {
    // `restartable`-like behaviour is unnecessary here: one request per screen, retry is user-driven.
    on<WeatherRequested>(_onRequested);
  }

  Future<void> _onRequested(
    WeatherRequested e,
    Emitter<WeatherState> emit,
  ) async {
    emit(const WeatherLoading());
    switch (await _getForecast(
      lat: e.lat,
      lng: e.lng,
      start: e.start,
      end: e.end,
    )) {
      case Ok(:final value):
        emit(WeatherLoaded(value));
      case Err(:final failure):
        emit(WeatherFailure(failure.message));
    }
  }
}
