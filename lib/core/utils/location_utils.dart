import 'dart:math' as math;

class LocationUtils {
  LocationUtils._();

  // ─────────────────────────────────────────────────────
  // Haversine formula — great-circle distance in km
  // ─────────────────────────────────────────────────────
  static double distanceKm(
    double lat1, double lng1,
    double lat2, double lng2,
  ) {
    const earthRadius = 6371.0; // km
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  static double _toRad(double deg) => deg * math.pi / 180;

  // ─────────────────────────────────────────────────────
  // ETA in minutes (assuming avg 30 km/h in-city traffic)
  // ─────────────────────────────────────────────────────
  static int etaMinutes(double distanceKm, {double avgSpeedKmh = 30}) {
    return ((distanceKm / avgSpeedKmh) * 60).ceil().clamp(2, 180);
  }

  // ─────────────────────────────────────────────────────
  // Fare calculation
  // ─────────────────────────────────────────────────────
  static double calculateFare(
    double distanceKm, {
    double baseFare    = 15.0,   // EGP — minimum flag-fall
    double perKmRate   = 8.0,    // EGP per km
    double trafficMult = 1.0,    // 1.0 = normal, 1.3 = heavy traffic
    double tierMult    = 1.0,    // Economy=1.0, Comfort=1.4, XL=1.8
  }) {
    final raw = (baseFare + distanceKm * perKmRate) * trafficMult * tierMult;
    return raw.clamp(20.0, 800.0); // min 20 EGP, max 800 EGP
  }

  // ─────────────────────────────────────────────────────
  // Format distance for display
  // ─────────────────────────────────────────────────────
  static String formatDistance(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    return '${km.toStringAsFixed(1)} km';
  }

  // ─────────────────────────────────────────────────────
  // Format duration for display
  // ─────────────────────────────────────────────────────
  static String formatDuration(int minutes) {
    if (minutes < 60) return '$minutes min';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  // ─────────────────────────────────────────────────────
  // Format fare for display
  // ─────────────────────────────────────────────────────
  static String formatFare(double egp) => '${egp.toStringAsFixed(0)} EGP';

  // ─────────────────────────────────────────────────────
  // Check if coordinate is within Egypt bounding box
  // ─────────────────────────────────────────────────────
  static bool isInEgypt(double lat, double lng) {
    return lat >= 22.0 && lat <= 31.7 && lng >= 25.0 && lng <= 37.0;
  }

  // ─────────────────────────────────────────────────────
  // Get readable time-ago label
  // ─────────────────────────────────────────────────────
  static String timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60)  return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60)  return '${diff.inMinutes}m ago';
    if (diff.inHours   < 24)  return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  // ─────────────────────────────────────────────────────
  // Format DateTime as HH:mm
  // ─────────────────────────────────────────────────────
  static String formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  // ─────────────────────────────────────────────────────
  // Greeting based on time of day
  // ─────────────────────────────────────────────────────
  static String greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }

  // ─────────────────────────────────────────────────────
  // Cairo city center coordinates (default map center)
  // ─────────────────────────────────────────────────────
  static const cairoCenterLat = 30.0444;
  static const cairoCenterLng = 31.2357;
}
