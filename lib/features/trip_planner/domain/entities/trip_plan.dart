import 'package:equatable/equatable.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/budget.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_style.dart';

/// A generated plan: route, dates, style and budget.
/// Weather is deliberately NOT part of it - forecasts go stale, so they are fetched live.
class TripPlan extends Equatable {
  final String id;
  final City source;
  final City destination;
  final DateTime startDate;
  final DateTime endDate;
  final TripStyle style;
  final Budget budget;
  final DateTime createdAt;

  const TripPlan({
    required this.id,
    required this.source,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.style,
    required this.budget,
    required this.createdAt,
  });

  int get days => endDate.difference(startDate).inDays + 1;
  int get nights => days - 1;

  @override
  List<Object?> get props => [
    id,
    source,
    destination,
    startDate,
    endDate,
    style,
    budget,
    createdAt,
  ];
}
