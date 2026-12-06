import 'package:solo_traveller_planner/core/error/exceptions.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/saved_trips/data/datasources/saved_trips_local_data_source.dart';
import 'package:solo_traveller_planner/features/saved_trips/data/models/saved_trip_model.dart';
import 'package:solo_traveller_planner/features/saved_trips/domain/repositories/saved_trips_repository.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';

class SavedTripsRepositoryImpl implements SavedTripsRepository {
  final SavedTripsLocalDataSource _local;
  SavedTripsRepositoryImpl(this._local);

  @override
  Future<Result<List<TripPlan>>> getTrips() async {
    try {
      return Ok<List<TripPlan>>(_local.getTrips());
    } on CacheException {
      return const Err<List<TripPlan>>(CacheFailure());
    }
  }

  @override
  Future<Result<void>> saveTrip(TripPlan plan) async {
    try {
      await _local.saveTrip(SavedTripModel.fromEntity(plan));
      return const Ok<void>(null);
    } on CacheException {
      return const Err<void>(CacheFailure());
    }
  }

  @override
  Future<Result<void>> deleteTrip(String id) async {
    try {
      await _local.deleteTrip(id);
      return const Ok<void>(null);
    } on CacheException {
      return const Err<void>(CacheFailure());
    }
  }
}
