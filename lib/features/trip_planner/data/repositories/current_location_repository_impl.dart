import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/data/datasources/current_location_data_source.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/repositories/current_location_repository.dart';

class CurrentLocationRepositoryImpl implements CurrentLocationRepository {
  final CurrentLocationDataSource _source;
  CurrentLocationRepositoryImpl(this._source);

  @override
  Future<Result<String>> currentPlaceLabel() async {
    try {
      return Ok(await _source.currentPlaceLabel());
    } on LocationException catch (e) {
      return Err(ValidationFailure(e.message));
    } catch (_) {
      return const Err(
        ValidationFailure(
          'Could not detect your current location. Please try again.',
        ),
      );
    }
  }
}
