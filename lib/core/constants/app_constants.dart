class AppConstants {
  AppConstants._();

  static const appName = 'Solo Tripper';

  /// Straight-line distance × this factor ≈ road/rail distance.
  static const roadFactor = 1.3;

  /// Open-Meteo's free forecast horizon (today + 15 days).
  static const forecastWindowDays = 16;

  /// How far ahead the date picker lets the user plan.
  static const maxPlanningDays = 365;

  static const savedTripsKey = 'saved_trips';
}
