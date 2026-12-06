import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/repositories/current_location_repository.dart';

/// Resolves the device's current position into a readable place name.
class GetCurrentPlace {
  final CurrentLocationRepository _repository;
  GetCurrentPlace(this._repository);

  Future<Result<String>> call() => _repository.currentPlaceLabel();
}
