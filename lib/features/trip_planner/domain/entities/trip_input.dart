import 'package:equatable/equatable.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_style.dart';

class TripInput extends Equatable {
  final String source;
  final String destination;
  final DateTime? startDate;
  final DateTime? endDate;
  final TripStyle style;

  const TripInput({
    required this.source,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.style,
  });

  @override
  List<Object?> get props => [source, destination, startDate, endDate, style];
}
