// ─────────────────────────────────────────────────────────
// Transport Mode — used across the whole app
// ─────────────────────────────────────────────────────────
enum TransportMode { car, bus, scooter, carpool }

extension TransportModeX on TransportMode {
  String get label {
    switch (this) {
      case TransportMode.car:     return 'Car Ride';
      case TransportMode.bus:     return 'Bus';
      case TransportMode.scooter: return 'Scooter';
      case TransportMode.carpool: return 'Carpool';
    }
  }

  String get emoji {
    switch (this) {
      case TransportMode.car:     return '🚗';
      case TransportMode.bus:     return '🚌';
      case TransportMode.scooter: return '🛵';
      case TransportMode.carpool: return '🚘';
    }
  }
}

// ─────────────────────────────────────────────────────────
// Booking status — shared across all modes
// ─────────────────────────────────────────────────────────
enum BookingStatus {
  upcoming,
  active,
  completed,
  cancelled,
}

extension BookingStatusX on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.upcoming:  return 'Upcoming';
      case BookingStatus.active:    return 'Active';
      case BookingStatus.completed: return 'Completed';
      case BookingStatus.cancelled: return 'Cancelled';
    }
  }
}

// ─────────────────────────────────────────────────────────
// Shared LatLng (reused from trip_entity but also needed standalone)
// ─────────────────────────────────────────────────────────
class TransportLatLng {
  final double lat;
  final double lng;
  const TransportLatLng(this.lat, this.lng);
  @override
  String toString() => '($lat, $lng)';
}
