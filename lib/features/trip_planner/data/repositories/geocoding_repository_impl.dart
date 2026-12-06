import 'package:solo_traveller_planner/core/network/guard.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/features/trip_planner/data/datasources/geocoding_remote_data_source.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/repositories/geocoding_repository.dart';

class GeocodingRepositoryImpl implements GeocodingRepository {
  final GeocodingRemoteDataSource _remote;
  GeocodingRepositoryImpl(this._remote);

  @override
  Future<Result<City>> geocode(String name) =>
      guardCall<City>(() => _remote.geocode(name));

  @override
  Future<Result<List<City>>> search(String query) =>
      guardCall<List<City>>(() => _remote.search(query));
}
