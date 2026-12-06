import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solo_traveller_planner/core/di/injection.dart';
import 'package:solo_traveller_planner/core/services/external_launcher.dart';
import 'package:solo_traveller_planner/features/saved_trips/presentation/bloc/saved_trips_bloc.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/usecases/generate_trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/usecases/search_cities.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/current_location/current_location_cubit.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/trip_actions/trip_actions_bloc.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/trip_planner/trip_planner_bloc.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/controllers/city_search_controller.dart';
import 'package:solo_traveller_planner/features/weather/domain/usecases/get_forecast.dart';
import 'package:solo_traveller_planner/features/weather/presentation/bloc/weather_bloc.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    await initDependencies();
  });
  tearDown(() => sl.reset());

  group('Dependency injection (catches a missing registration before runtime)', () {
    test('every BLoC / cubit used by the screens can be created', () async {
      final blocs = [
        sl<TripPlannerBloc>(),
        sl<TripActionsBloc>(),
        sl<WeatherBloc>(),
        sl<SavedTripsBloc>(),
        sl<CurrentLocationCubit>(),
      ];
      expect(blocs, everyElement(isNotNull));
      for (final b in blocs) {
        await b.close();
      }
    });

    test('use cases, services and controller resolve', () {
      expect(sl<GenerateTripPlan>(), isNotNull);
      expect(sl<GetForecast>(), isNotNull);
      expect(sl<SearchCities>(), isNotNull);
      expect(sl<CitySearchController>(), isNotNull);
      expect(sl<ExternalLauncher>(), isNotNull);
    });

    test('BLoCs are factories: each screen gets its own instance', () async {
      final a = sl<WeatherBloc>();
      final b = sl<WeatherBloc>();
      expect(identical(a, b), isFalse);
      await a.close();
      await b.close();
    });

    test('the use case and launcher are shared singletons', () {
      expect(identical(sl<GenerateTripPlan>(), sl<GenerateTripPlan>()), isTrue);
      expect(identical(sl<ExternalLauncher>(), sl<ExternalLauncher>()), isTrue);
    });
  });
}
