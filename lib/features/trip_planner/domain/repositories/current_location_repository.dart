import 'package:solo_traveller_planner/core/result.dart';

abstract class CurrentLocationRepository {
  /// Human-readable place for the device's position, e.g. "Chennai, India".
  Future<Result<String>> currentPlaceLabel();
}
