import 'package:equatable/equatable.dart';

class Farmer extends Equatable {
  const Farmer({
    required this.id,
    required this.name,
    required this.village,
    required this.specialty,
    required this.rating,
    required this.years,
    required this.emoji,
    required this.bio,
    required this.products,
  });

  final String id;
  final String name;
  final String village;
  final String specialty;
  final double rating;
  final int years;
  final String emoji;
  final String bio;
  final List<String> products;

  @override
  List<Object?> get props => [id];
}
