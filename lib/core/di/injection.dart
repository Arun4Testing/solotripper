import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solo_traveller_planner/core/network/dio_client.dart';
import 'package:solo_traveller_planner/core/services/external_launcher.dart';
import 'package:solo_traveller_planner/features/saved_trips/data/datasources/saved_trips_local_data_source.dart';
import 'package:solo_traveller_planner/features/saved_trips/data/repositories/saved_trips_repository_impl.dart';
import 'package:solo_traveller_planner/features/saved_trips/domain/repositories/saved_trips_repository.dart';
import 'package:solo_traveller_planner/features/saved_trips/domain/usecases/saved_trip_usecases.dart';
import 'package:solo_traveller_planner/features/saved_trips/presentation/bloc/saved_trips_bloc.dart';
import 'package:solo_traveller_planner/features/trip_planner/data/datasources/current_location_data_source.dart';
import 'package:solo_traveller_planner/features/trip_planner/data/datasources/geocoding_remote_data_source.dart';
import 'package:solo_traveller_planner/features/trip_planner/data/repositories/current_location_repository_impl.dart';
import 'package:solo_traveller_planner/features/trip_planner/data/repositories/geocoding_repository_impl.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/repositories/current_location_repository.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/repositories/geocoding_repository.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/budget_calculator.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/usecases/generate_trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/usecases/get_current_place.dart' show GetCurrentPlace;
import 'package:solo_traveller_planner/features/trip_planner/domain/usecases/search_cities.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/current_location/current_location_cubit.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/trip_actions/trip_actions_bloc.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/trip_planner/trip_planner_bloc.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/controllers/city_search_controller.dart';
import 'package:solo_traveller_planner/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:solo_traveller_planner/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:solo_traveller_planner/features/weather/domain/repositories/weather_repository.dart';
import 'package:solo_traveller_planner/features/weather/domain/usecases/get_forecast.dart';
import 'package:solo_traveller_planner/features/weather/presentation/bloc/weather_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  // Core / external
  sl.registerLazySingleton<SharedPreferences>(() => prefs);
  sl.registerLazySingleton<Dio>(createDio);
  sl.registerLazySingleton(() => ExternalLauncher());

  // trip_planner
  sl.registerLazySingleton(() => GeocodingRemoteDataSource(sl()));
  sl.registerLazySingleton<GeocodingRepository>(
    () => GeocodingRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => const BudgetCalculator());
  sl.registerLazySingleton(() => GenerateTripPlan(sl(), sl()));
  sl.registerFactory(() => TripPlannerBloc(sl()));
  sl.registerFactory(() => TripActionsBloc(sl()));

  // weather
  sl.registerLazySingleton(() => WeatherRemoteDataSource(sl()));
  sl.registerLazySingleton<WeatherRepository>(
    () => WeatherRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetForecast(sl()));
  sl.registerFactory(() => WeatherBloc(sl()));

  // saved_trips
  sl.registerLazySingleton(() => SavedTripsLocalDataSource(sl()));
  sl.registerLazySingleton<SavedTripsRepository>(
    () => SavedTripsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetSavedTrips(sl()));
  sl.registerLazySingleton(() => SaveTrip(sl()));
  sl.registerLazySingleton(() => DeleteTrip(sl()));
  sl.registerFactory(() => SavedTripsBloc(sl(), sl(), sl()));
  // --- current location ---
sl.registerLazySingleton(() => CurrentLocationDataSource(sl()));
sl.registerLazySingleton<CurrentLocationRepository>(
  () => CurrentLocationRepositoryImpl(sl()),
);
sl.registerLazySingleton(() => GetCurrentPlace(sl()));
sl.registerFactory(() => CurrentLocationCubit(sl()));

// --- city autocomplete (GeocodingRepository is already registered) ---
sl.registerLazySingleton(() => SearchCities(sl()));
sl.registerFactory(() => CitySearchController(sl()));
}
