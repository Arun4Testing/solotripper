import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solo_traveller_planner/core/constants/app_constants.dart';
import 'package:solo_traveller_planner/core/di/injection.dart';
import 'package:solo_traveller_planner/core/theme/app_theme.dart';
import 'package:solo_traveller_planner/features/saved_trips/presentation/bloc/saved_trips_bloc.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/bloc/trip_planner/trip_planner_bloc.dart';
import 'package:solo_traveller_planner/features/trip_planner/presentation/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const SoloTravellerApp());
}

class SoloTravellerApp extends StatelessWidget {
  const SoloTravellerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // App-level BLoCs: the planner drives the home screen, saved trips are used everywhere.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<TripPlannerBloc>()),
        BlocProvider(
          create: (_) => sl<SavedTripsBloc>()..add(const SavedTripsRequested()),
        ),
      ],
      child: SafeArea(
        child: MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: const HomePage(),
        ),
      ),
    );
  }
}
