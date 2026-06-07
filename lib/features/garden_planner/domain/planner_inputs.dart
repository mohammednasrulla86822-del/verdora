import 'package:flutter/material.dart';

/// Where the user wants to grow.
enum PlaceType {
  apartmentBalcony('Apartment Balcony', 'Compact, semi-outdoor space', '🪴', Icons.balcony_rounded),
  backyardGarden('Backyard Garden', 'Open ground, full sun', '🌳', Icons.yard_rounded),
  officeDesk('Office Desk', 'Indoor, controlled light', '💼', Icons.desk_rounded),
  livingRoom('Living Room', 'Indoor, ambient light', '🛋️', Icons.weekend_rounded),
  kitchenWindow('Kitchen Window', 'Bright sill, edible-friendly', '🍳', Icons.kitchen_rounded),
  rooftopTerrace('Rooftop Terrace', 'Full sun, exposed wind', '🏙️', Icons.roofing_rounded);

  const PlaceType(this.label, this.subtitle, this.emoji, this.icon);
  final String label;
  final String subtitle;
  final String emoji;
  final IconData icon;
}

enum SpaceSize {
  small('Small', 'Under 50 sq ft · A few pots'),
  medium('Medium', '50–200 sq ft · Patio or balcony'),
  large('Large', '200+ sq ft · Full garden');

  const SpaceSize(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

enum SunlightLevel {
  low('Low light', 'Mostly shade · under 4 hrs', '🌑'),
  partial('Partial sun', '4–6 hrs filtered', '⛅'),
  bright('Bright sun', '6+ hrs direct', '☀️');

  const SunlightLevel(this.label, this.subtitle, this.emoji);
  final String label;
  final String subtitle;
  final String emoji;
}

enum GardenGoal {
  airPurify('Cleaner air', 'NASA-rated air purifiers', '💨'),
  edible('Kitchen herbs', 'Snip & cook fresh', '🍳'),
  decor('Style my space', 'Statement & decor plants', '✨'),
  lowMaintenance('Low effort', 'I forget to water', '😅');

  const GardenGoal(this.label, this.subtitle, this.emoji);
  final String label;
  final String subtitle;
  final String emoji;
}
