import 'package:solo_traveller_planner/core/constants/app_constants.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/core/utils/formatters.dart';
import 'package:solo_traveller_planner/features/weather/domain/entities/forecast.dart';
import 'package:solo_traveller_planner/features/weather/domain/repositories/weather_repository.dart';

class GetForecast {
  final WeatherRepository _repo;
  GetForecast(this._repo);

  static const _outOfRange =
      'Forecast is only available for upcoming dates within the next '
      '${AppConstants.forecastWindowDays} days.';

  Future<Result<Forecast>> call({
    required double lat,
    required double lng,
    required DateTime start,
    required DateTime end,
  }) async {
    final today = dateOnly(DateTime.now());
    final lastDay = today.add(
      const Duration(days: AppConstants.forecastWindowDays - 1),
    );

    // Clip the trip to the window the API supports.
    final from = start.isBefore(today) ? today : start;
    final to = end.isBefore(lastDay) ? end : lastDay;

    if (from.isAfter(lastDay) || to.isBefore(from)) {
      return const Ok(Forecast(days: [], note: _outOfRange));
    }

    switch (await _repo.getDailyForecast(
      lat: lat,
      lng: lng,
      start: from,
      end: to,
    )) {
      case Ok(:final value):
        final clipped = from.isAfter(start) || to.isBefore(end);
        return Ok(Forecast(days: value, note: clipped ? _outOfRange : null));
      case Err(:final failure):
        return Err(failure);
    }
  }
}
