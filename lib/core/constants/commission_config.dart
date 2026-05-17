/// Commission earned by the platform per passenger per trip.
/// All revenue calculations go through this class.
class CommissionConfig {
  CommissionConfig._();

  // ── Platform commission ─────────────────────────────────
  /// 2 EGP per passenger per trip (all modes)
  static const double perPassengerEgp = 2.0;

  // ── Per transport mode ──────────────────────────────────
  /// Car: 2 EGP × number of passengers in the car
  static double carCommission(int passengerCount) =>
      perPassengerEgp * passengerCount;

  /// Scooter: always 1 passenger → 2 EGP flat
  static double scooterCommission() => perPassengerEgp;

  /// Carpool: 2 EGP × number of booked seats
  static double carpoolCommission(int seatsBooked) =>
      perPassengerEgp * seatsBooked;

  /// Bus: 2 EGP per ticket sold
  static double busCommission(int tickets) => perPassengerEgp * tickets;

  // ── Fare breakdown ───────────────────────────────────────
  /// Driver receives: fare - commission
  static double driverPayout(double fare, int passengerCount) =>
      fare - carCommission(passengerCount);

  /// Platform total from a trip
  static double platformRevenue(int passengerCount) =>
      carCommission(passengerCount);

  // ── Base fare rates (EGP) ────────────────────────────────
  static const double carBaseFare     = 15.0;  // flag fall
  static const double carPerKm        = 8.0;   // per km
  static const double scooterBaseFare = 10.0;  // flag fall
  static const double scooterPerKm    = 5.0;   // per km
  static const double busFlat         = 8.0;   // flat per route

  // ── Tier multipliers (car) ────────────────────────────────
  static const double economyMult = 1.0;
  static const double comfortMult = 1.4;
  static const double xlMult      = 1.8;

  // ── Calculate fare ────────────────────────────────────────
  static double calculateCarFare(double distanceKm, {double tierMult = 1.0}) {
    final raw = (carBaseFare + distanceKm * carPerKm) * tierMult;
    return raw.clamp(20.0, 800.0);
  }

  static double calculateScooterFare(double distanceKm) {
    final raw = scooterBaseFare + distanceKm * scooterPerKm;
    return raw.clamp(15.0, 300.0);
  }

  // ── Summary label ─────────────────────────────────────────
  static String commissionLabel(int passengers) =>
      '${(perPassengerEgp * passengers).toStringAsFixed(0)} EGP '
      '($passengers × ${perPassengerEgp.toStringAsFixed(0)} EGP)';
}
