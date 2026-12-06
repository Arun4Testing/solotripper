
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/core/utils/formatters.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_input.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/repositories/geocoding_repository.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/budget_calculator.dart';

class GenerateTripPlan {
  final GeocodingRepository _geocoding;
  final BudgetCalculator _calculator;

  GenerateTripPlan(this._geocoding, this._calculator);

  Future<Result<TripPlan>> call(TripInput input) async {
    final src = input.source.trim();
    final dst = input.destination.trim();

    // City validation
    if (src.isEmpty || dst.isEmpty) {
      return const Err(
        ValidationFailure('Enter both source and destination city.'),
      );
    }

    if (src.toLowerCase() == dst.toLowerCase()) {
      return const Err(
        ValidationFailure('Source and destination must be different.'),
      );
    }

    // Date null validation
    final startDate = input.startDate;
    final endDate = input.endDate;

    if (startDate == null || endDate == null) {
      return const Err(
        ValidationFailure('Please select your travel dates.'),
      );
    }

    final today = dateOnly(DateTime.now());

    // Date range validation
    if (startDate.isBefore(today)) {
      return const Err(
        ValidationFailure('Start date cannot be in the past.'),
      );
    }

    if (endDate.isBefore(startDate)) {
      return const Err(
        ValidationFailure(
          'Return date must be on or after the start date.',
        ),
      );
    }

    // Geocode both cities in parallel
    final results = await Future.wait([
      _geocoding.geocode(src),
      _geocoding.geocode(dst),
    ]);

    final City from;
    final City to;

    switch (results[0]) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        from = value;
    }

    switch (results[1]) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        to = value;
    }

    // Calculate trip duration
    final days = endDate.difference(startDate).inDays + 1;

    // Generate trip plan
    return Ok(
      TripPlan(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        source: from,
        destination: to,
        startDate: startDate,
        endDate: endDate,
        style: input.style,
        budget: _calculator.calculate(
          from: from,
          to: to,
          days: days,
          style: input.style,
        ),
        createdAt: DateTime.now(),
      ),
    );
  }
}
