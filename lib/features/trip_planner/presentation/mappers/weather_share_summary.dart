import 'package:solo_traveller_planner/features/weather/domain/services/weather_summary.dart';
import 'package:solo_traveller_planner/features/weather/presentation/bloc/weather_bloc.dart';

/// One-line weather text for the share / WhatsApp message, or null while
/// the forecast isn't loaded. Keeps domain formatting out of the widget.
String? weatherShareSummary(WeatherState state) =>
    state is WeatherLoaded ? weatherSummary(state.forecast.days) : null;
