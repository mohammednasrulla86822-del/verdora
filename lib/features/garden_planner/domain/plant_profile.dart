/// Traits used by the AI planner to match plants to a user's space.
enum LightNeed { low, medium, high }

enum WaterNeed { low, medium, high }

enum Placement { indoor, outdoor, both }

class PlantProfile {
  const PlantProfile({
    required this.productId,
    required this.light,
    required this.water,
    required this.placement,
    required this.airPurifying,
    required this.edible,
    required this.beginnerFriendly,
    required this.maxHeightCm,
    required this.reason,
  });

  final String productId;
  final LightNeed light;
  final WaterNeed water;
  final Placement placement;
  final bool airPurifying;
  final bool edible;
  final bool beginnerFriendly;
  final int maxHeightCm;

  /// Default sentence used in the AI plan card when this plant is picked.
  /// The planner can override with a more contextual reason.
  final String reason;
}
