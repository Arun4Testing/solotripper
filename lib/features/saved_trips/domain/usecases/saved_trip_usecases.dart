import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/saved_trips/domain/repositories/saved_trips_repository.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';

class GetSavedTrips {
  final SavedTripsRepository _repo;
  GetSavedTrips(this._repo);
  Future<Result<List<TripPlan>>> call() => _repo.getTrips();
}

class SaveTrip {
  final SavedTripsRepository _repo;
  SaveTrip(this._repo);
  Future<Result<void>> call(TripPlan plan) => _repo.saveTrip(plan);
}

class DeleteTrip {
  final SavedTripsRepository _repo;
  DeleteTrip(this._repo);
  Future<Result<void>> call(String id) => _repo.deleteTrip(id);
}
