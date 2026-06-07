import '../../../core/data/mock_data.dart';
import '../../shop/domain/product.dart';
import '../domain/plant_profile.dart';
import '../domain/planner_inputs.dart';

class PlantRecommendation {
  const PlantRecommendation({
    required this.product,
    required this.profile,
    required this.reason,
    required this.score,
  });
  final Product product;
  final PlantProfile profile;
  final String reason;
  final int score;
}

class GardenPlan {
  const GardenPlan({
    required this.title,
    required this.summary,
    required this.tip,
    required this.recommendations,
  });
  final String title;
  final String summary;
  final String tip;
  final List<PlantRecommendation> recommendations;
}

/// Deterministic plant-to-context matcher used by the AI planner.
/// Scores every plant profile against the user's inputs and returns the
/// top picks with contextual reasoning.
class PlantMatchEngine {
  PlantMatchEngine();

  GardenPlan generate({
    required PlaceType place,
    required SpaceSize size,
    required SunlightLevel sunlight,
    required GardenGoal goal,
  }) {
    final candidates = MockData.plantProfiles.entries.toList();
    final scored = <PlantRecommendation>[];

    for (final entry in candidates) {
      final profile = entry.value;
      final product = MockData.products.firstWhere(
        (p) => p.id == entry.key,
        orElse: () => MockData.products.first,
      );
      if (product.id != entry.key) continue;

      var score = 0;
      final reasons = <String>[];

      // ── Placement ──
      final wantIndoor = _isIndoor(place);
      if (wantIndoor && profile.placement == Placement.indoor) {
        score += 30;
      } else if (!wantIndoor && profile.placement == Placement.outdoor) {
        score += 30;
      } else if (profile.placement == Placement.both) {
        score += 18;
      } else {
        score -= 25; // wrong placement
      }

      // ── Sunlight ──
      final wantLight = _sunlightToNeed(sunlight);
      if (profile.light == wantLight) {
        score += 25;
      } else if (_diff(profile.light.index, wantLight.index) == 1) {
        score += 8;
      } else {
        score -= 12;
      }

      // ── Size ──
      final maxH = profile.maxHeightCm;
      if (size == SpaceSize.small && maxH <= 90) {
        score += 18;
      } else if (size == SpaceSize.medium && maxH <= 200) {
        score += 14;
      } else if (size == SpaceSize.large) {
        score += 10;
      } else if (size == SpaceSize.small && maxH > 150) {
        score -= 20;
      }

      // ── Goal ──
      switch (goal) {
        case GardenGoal.airPurify:
          if (profile.airPurifying) {
            score += 30;
            reasons.add('NASA-rated air purifier');
          }
        case GardenGoal.edible:
          if (profile.edible) {
            score += 30;
            reasons.add('Edible — snip and cook');
          }
        case GardenGoal.decor:
          if (!profile.edible && profile.maxHeightCm > 40) {
            score += 18;
            reasons.add('Decorative statement');
          }
        case GardenGoal.lowMaintenance:
          if (profile.beginnerFriendly && profile.water == WaterNeed.low) {
            score += 25;
            reasons.add('Survives weeks without water');
          }
      }

      // ── Place-specific bias ──
      if (place == PlaceType.officeDesk &&
          profile.placement == Placement.indoor &&
          profile.light == LightNeed.low) {
        score += 12;
      }
      if (place == PlaceType.kitchenWindow && profile.edible) {
        score += 18;
        reasons.add('Pluck directly into the pan');
      }
      if (place == PlaceType.backyardGarden &&
          profile.maxHeightCm > 200) {
        score += 8;
      }

      if (score <= 10) continue;

      final reason = reasons.isNotEmpty ? reasons.first : profile.reason;
      scored.add(PlantRecommendation(
        product: product,
        profile: profile,
        reason: reason,
        score: score,
      ));
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    final picks = scored.take(_pickCount(size)).toList();

    return GardenPlan(
      title: _title(place, goal),
      summary: _summary(place, size, sunlight, goal),
      tip: _tip(sunlight, goal),
      recommendations: picks,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────

  bool _isIndoor(PlaceType p) =>
      p == PlaceType.officeDesk ||
      p == PlaceType.livingRoom ||
      p == PlaceType.kitchenWindow;

  LightNeed _sunlightToNeed(SunlightLevel s) => switch (s) {
        SunlightLevel.low => LightNeed.low,
        SunlightLevel.partial => LightNeed.medium,
        SunlightLevel.bright => LightNeed.high,
      };

  int _diff(int a, int b) => (a - b).abs();

  int _pickCount(SpaceSize size) => switch (size) {
        SpaceSize.small => 4,
        SpaceSize.medium => 6,
        SpaceSize.large => 8,
      };

  String _title(PlaceType place, GardenGoal goal) {
    final placeBit = switch (place) {
      PlaceType.apartmentBalcony => 'Balcony',
      PlaceType.backyardGarden => 'Backyard',
      PlaceType.officeDesk => 'Office',
      PlaceType.livingRoom => 'Living Room',
      PlaceType.kitchenWindow => 'Kitchen Window',
      PlaceType.rooftopTerrace => 'Rooftop',
    };
    final goalBit = switch (goal) {
      GardenGoal.airPurify => 'Clean-Air',
      GardenGoal.edible => 'Kitchen-Herb',
      GardenGoal.decor => 'Designer',
      GardenGoal.lowMaintenance => 'Easy-Care',
    };
    return 'Your $goalBit $placeBit Garden';
  }

  String _summary(
      PlaceType place, SpaceSize size, SunlightLevel sun, GardenGoal goal) {
    final sentences = <String>[];

    sentences.add(switch (place) {
      PlaceType.apartmentBalcony =>
        'A balcony plan optimised for compact vertical growth.',
      PlaceType.backyardGarden =>
        'A full backyard layout that uses your ground and sky.',
      PlaceType.officeDesk =>
        'A desk-friendly plan that survives AC, fluorescents and forgotten weekends.',
      PlaceType.livingRoom =>
        'Statement greenery sized for living-room corners and side tables.',
      PlaceType.kitchenWindow =>
        'A kitchen-window herb garden you\'ll harvest from weekly.',
      PlaceType.rooftopTerrace =>
        'A sun-loving rooftop mix tough enough for wind and heat.',
    });

    sentences.add(switch (sun) {
      SunlightLevel.low =>
        'Every plant chosen tolerates low light — no south-facing window needed.',
      SunlightLevel.partial =>
        'Tuned for partial sun — east or west exposure works well.',
      SunlightLevel.bright =>
        'These plants love bright direct sun — your space is a gift.',
    });

    sentences.add(switch (goal) {
      GardenGoal.airPurify =>
        'Every pick actively filters indoor air pollutants.',
      GardenGoal.edible =>
        'Each one is edible — you can build meals around what you grow.',
      GardenGoal.decor =>
        'Designed to be photographed — sculptural shapes and rich colours.',
      GardenGoal.lowMaintenance =>
        'All beginner-grade — weekly water, occasional fertiliser, done.',
    });

    return sentences.join(' ');
  }

  String _tip(SunlightLevel sun, GardenGoal goal) {
    if (goal == GardenGoal.edible) {
      return 'Pinch the tops of herbs weekly — they\'ll get bushier instead of bolting.';
    }
    if (goal == GardenGoal.airPurify) {
      return 'Wipe leaves with a damp cloth monthly — dust reduces air-purifying capacity by ~40%.';
    }
    if (sun == SunlightLevel.low) {
      return 'Rotate pots 90° each week so every side gets its share of light.';
    }
    if (sun == SunlightLevel.bright) {
      return 'In Coimbatore summers, mulch the topsoil to keep roots cool.';
    }
    return 'Check soil moisture with a finger before watering — top inch should be dry.';
  }
}
