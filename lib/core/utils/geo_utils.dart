import 'dart:math' as math;

/// Computes great-circle distance in meters between two lat/lng points.
double haversineMeters(
  double lat1,
  double lon1,
  double lat2,
  double lon2,
) {
  const double earthRadiusM = 6371000.0;
  double toRad(double deg) => deg * math.pi / 180.0;

  final dLat = toRad(lat2 - lat1);
  final dLon = toRad(lon2 - lon1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(toRad(lat1)) *
          math.cos(toRad(lat2)) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadiusM * c;
}

/// Level progress helper matching server formula: level = floor(sqrt(xp / 50)) + 1.
int xpForLevel(int level) => (level - 1) * (level - 1) * 50;

double levelProgress(int totalXp, int level) {
  final start = xpForLevel(level);
  final end = xpForLevel(level + 1);
  if (end <= start) return 0;
  return ((totalXp - start) / (end - start)).clamp(0.0, 1.0);
}
