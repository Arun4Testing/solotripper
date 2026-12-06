import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:solo_traveller_planner/core/constants/app_constants.dart';
import 'package:solo_traveller_planner/core/error/exceptions.dart';
import 'package:solo_traveller_planner/features/saved_trips/data/models/saved_trip_model.dart';

class SavedTripsLocalDataSource {
  final SharedPreferences _prefs;
  SavedTripsLocalDataSource(this._prefs);

  List<SavedTripModel> getTrips() {
    try {
      final raw = _prefs.getStringList(AppConstants.savedTripsKey) ?? [];
      return raw
          .map(
            (s) =>
                SavedTripModel.fromJson(jsonDecode(s) as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      throw CacheException();
    }
  }

  /// Upsert by id, newest first.
  Future<void> saveTrip(SavedTripModel trip) async {
    final list = getTrips().where((t) => t.id != trip.id).toList()
      ..insert(0, trip);
    await _write(list);
  }

  Future<void> deleteTrip(String id) async {
    await _write(getTrips().where((t) => t.id != id).toList());
  }

  Future<void> _write(List<SavedTripModel> trips) async {
    final ok = await _prefs.setStringList(
      AppConstants.savedTripsKey,
      trips.map((t) => jsonEncode(t.toJson())).toList(),
    );
    if (!ok) throw CacheException();
  }
}
