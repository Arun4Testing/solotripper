import 'package:equatable/equatable.dart';

class Budget extends Equatable {
  final int distanceKm;
  final int travel;
  final int stay;
  final int food;
  final int localTransport;

  const Budget({
    required this.distanceKm,
    required this.travel,
    required this.stay,
    required this.food,
    required this.localTransport,
  });

int get total =>
    ((travel + stay + food + localTransport) * 1.15).round();
    
  @override
  List<Object?> get props => [distanceKm, travel, stay, food, localTransport];
}
