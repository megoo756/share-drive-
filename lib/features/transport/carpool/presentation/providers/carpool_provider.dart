import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_drive/features/transport/carpool/domain/entities/carpool_entity.dart';

// ─── All carpool trips ────────────────────────────────────
final carpoolTripsProvider =
    StateNotifierProvider<CarpoolTripsNotifier, List<CarpoolTrip>>(
  (ref) => CarpoolTripsNotifier(),
);

class CarpoolTripsNotifier extends StateNotifier<List<CarpoolTrip>> {
  CarpoolTripsNotifier() : super(MockCarpoolData.trips);

  void refresh() => state = MockCarpoolData.trips;

  void bookSeat(String tripId, String passengerId, String passengerName, int seats) {
    state = state.map((t) {
      if (t.id == tripId && t.availableSeats >= seats) {
        final booking = CarpoolBooking(
          id: 'booking_${DateTime.now().millisecondsSinceEpoch}',
          carpoolTripId: tripId,
          passengerId: passengerId,
          passengerName: passengerName,
          seats: seats,
          totalPaid: t.pricePerSeat * seats,
          bookedAt: DateTime.now(),
        );
        return CarpoolTrip(
          id: t.id, driverId: t.driverId,
          driverName: t.driverName, driverRating: t.driverRating,
          vehicleModel: t.vehicleModel, vehiclePlate: t.vehiclePlate,
          originCity: t.originCity, destinationCity: t.destinationCity,
          originLatLng: t.originLatLng, destinationLatLng: t.destinationLatLng,
          departureTime: t.departureTime,
          totalSeats: t.totalSeats,
          bookedSeats: t.bookedSeats + seats,
          pricePerSeat: t.pricePerSeat,
          allowLuggage: t.allowLuggage, allowPets: t.allowPets,
          smokingAllowed: t.smokingAllowed, status: t.status,
          bookings: [...t.bookings, booking],
        );
      }
      return t;
    }).toList();
  }
}

// ─── Search filter state ─────────────────────────────────
class CarpoolFilter {
  final String origin;
  final String destination;
  final DateTime? date;
  final int minSeats;

  const CarpoolFilter({
    this.origin = '',
    this.destination = '',
    this.date,
    this.minSeats = 1,
  });

  CarpoolFilter copyWith({
    String? origin, String? destination,
    DateTime? date, int? minSeats,
  }) => CarpoolFilter(
    origin: origin ?? this.origin,
    destination: destination ?? this.destination,
    date: date ?? this.date,
    minSeats: minSeats ?? this.minSeats,
  );

  bool get isEmpty => origin.isEmpty && destination.isEmpty && date == null;
}

final carpoolFilterProvider = StateProvider<CarpoolFilter>((_) => const CarpoolFilter());

final filteredCarpoolTripsProvider = Provider<List<CarpoolTrip>>((ref) {
  final trips  = ref.watch(carpoolTripsProvider);
  final filter = ref.watch(carpoolFilterProvider);

  return trips.where((t) {
    if (filter.origin.isNotEmpty &&
        !t.originCity.toLowerCase().contains(filter.origin.toLowerCase())) {
      return false;
    }
    if (filter.destination.isNotEmpty &&
        !t.destinationCity.toLowerCase().contains(filter.destination.toLowerCase())) {
      return false;
    }
    if (t.availableSeats < filter.minSeats) return false;
    if (filter.date != null) {
      final d = filter.date!;
      if (t.departureTime.year  != d.year  ||
          t.departureTime.month != d.month ||
          t.departureTime.day   != d.day) {
        return false;
      }
    }
    return true;
  }).toList();
});
