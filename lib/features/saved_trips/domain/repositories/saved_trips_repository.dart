import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';

abstract class SavedTripsRepository {
  Future<Result<List<TripPlan>>> getTrips();
  Future<Result<void>> saveTrip(TripPlan plan);
  Future<Result<void>> deleteTrip(String id);
}
