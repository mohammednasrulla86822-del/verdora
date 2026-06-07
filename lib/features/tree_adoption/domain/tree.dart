import 'package:equatable/equatable.dart';

class Tree extends Equatable {
  const Tree({
    required this.id,
    required this.species,
    required this.emoji,
    required this.location,
    required this.ageYears,
    required this.co2KgPerYear,
    required this.annualCost,
  });

  final String id;
  final String species;
  final String emoji;
  final String location;
  final int ageYears;
  final int co2KgPerYear;
  final double annualCost;

  @override
  List<Object?> get props => [id];
}
