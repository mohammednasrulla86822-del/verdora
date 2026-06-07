/// Time-of-day greeting generator for Verdore.
///
/// Phrases are nature-themed (basil, dew, golden hour, moonlit garden) and
/// rotate by date so the user doesn't see the same line every day, while
/// staying stable within a single day (so the home doesn't flicker as it
/// rebuilds). When [firstName] is provided it's appended in a friendly way.
///
/// Example outputs:
///   "Dew on the leaves, Ajmal 🌱"
///   "Golden hour, Priya 🌻"
///   "Burning the midnight basil 🌿"
class Greetings {
  Greetings._();

  static const _preDawn = [
    'Before the birds 🌒',
    'First light, soon 🌅',
    'A sleeping garden',
    'The dew is settling 💧',
  ];

  static const _earlyMorning = [
    'Dew on the leaves 🌱',
    'Good morning, sunshine ☀️',
    'A fresh harvest day 🌾',
    'Morning, friend 🌿',
    'Coimbatore is waking up',
  ];

  static const _lateMorning = [
    'Bright morning 🌤️',
    'Coffee & greens ☕',
    'Sun-up energy',
    'A blooming morning 🌼',
  ];

  static const _noon = [
    'Midday glow ☀️',
    'Lunch from the soil 🥗',
    'The sun is high',
    'Noon in the garden',
  ];

  static const _afternoon = [
    'Sun-kissed afternoon 🌻',
    'Golden hour incoming',
    'Slow afternoon vibes 🌿',
    'Afternoon, friend',
  ];

  static const _earlyEvening = [
    'Golden hour ✨',
    'Cool of the day 🌅',
    'Evening, finally 🌇',
    'Twilight greens 🌿',
  ];

  static const _night = [
    'Moonlit garden 🌙',
    'A quiet, planty night',
    'Winding down 🍃',
    'Restful evening',
  ];

  static const _lateNight = [
    'Burning the midnight basil 🌿',
    'Still up? 🌙',
    'A night owl gardener',
    'Late-night green dreams ✨',
  ];

  /// Returns a poetic, time-aware greeting. Same all day, changes daily.
  ///
  /// If [firstName] is non-empty it's appended naturally (",  Ajmal").
  /// Pass `DateTime` explicitly in tests; defaults to [DateTime.now].
  static String forNow({String? firstName, DateTime? now}) {
    final n = now ?? DateTime.now();
    final h = n.hour;

    final bucket = switch (h) {
      < 4 => _lateNight,
      < 6 => _preDawn,
      < 9 => _earlyMorning,
      < 12 => _lateMorning,
      < 14 => _noon,
      < 17 => _afternoon,
      < 20 => _earlyEvening,
      < 23 => _night,
      _ => _lateNight,
    };

    // Deterministic-but-rotating pick: hash day-of-year + bucket index so the
    // same person sees the same phrase all day and a different one tomorrow.
    final dayKey = n.year * 1000 + _dayOfYear(n);
    final phrase = bucket[(dayKey + h) % bucket.length];

    if (firstName == null || firstName.trim().isEmpty) return phrase;
    return '$phrase, ${firstName.trim()}';
  }

  static int _dayOfYear(DateTime date) {
    final start = DateTime(date.year);
    return date.difference(start).inDays + 1;
  }
}
