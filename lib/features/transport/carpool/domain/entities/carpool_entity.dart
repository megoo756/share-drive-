import 'package:share_drive/features/transport/shared/entities/transport_entities.dart';

// ─────────────────────────────────────────────────────────
// Carpool Trip (driver posts → passengers join)
// ─────────────────────────────────────────────────────────
class CarpoolTrip {
  final String id;
  final String driverId;
  final String driverName;
  final double driverRating;
  final String vehicleModel;
  final String vehiclePlate;

  final String originCity;
  final String destinationCity;
  final TransportLatLng originLatLng;
  final TransportLatLng destinationLatLng;

  final DateTime departureTime;
  final int totalSeats;
  final int bookedSeats;
  final double pricePerSeat;   // EGP

  final bool allowLuggage;
  final bool allowPets;
  final bool smokingAllowed;

  final BookingStatus status;
  final List<CarpoolBooking> bookings;

  const CarpoolTrip({
    required this.id,
    required this.driverId,
    required this.driverName,
    required this.driverRating,
    required this.vehicleModel,
    required this.vehiclePlate,
    required this.originCity,
    required this.destinationCity,
    required this.originLatLng,
    required this.destinationLatLng,
    required this.departureTime,
    required this.totalSeats,
    required this.bookedSeats,
    required this.pricePerSeat,
    required this.allowLuggage,
    required this.allowPets,
    required this.smokingAllowed,
    this.status = BookingStatus.upcoming,
    this.bookings = const [],
  });

  int get availableSeats => totalSeats - bookedSeats;
  bool get hasSeats => availableSeats > 0;

  String get departureLabel {
    final now = DateTime.now();
    final diff = departureTime.difference(now);
    if (diff.inHours < 1)  return 'in ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'in ${diff.inHours}h ${diff.inMinutes % 60}m';
    return '${departureTime.day}/${departureTime.month}  '
        '${departureTime.hour.toString().padLeft(2, '0')}:'
        '${departureTime.minute.toString().padLeft(2, '0')}';
  }
}

// ─────────────────────────────────────────────────────────
// Carpool Booking (passenger books a seat)
// ─────────────────────────────────────────────────────────
class CarpoolBooking {
  final String id;
  final String carpoolTripId;
  final String passengerId;
  final String passengerName;
  final int seats;
  final double totalPaid;
  final BookingStatus status;
  final DateTime bookedAt;

  const CarpoolBooking({
    required this.id,
    required this.carpoolTripId,
    required this.passengerId,
    required this.passengerName,
    required this.seats,
    required this.totalPaid,
    this.status = BookingStatus.upcoming,
    required this.bookedAt,
  });
}

// ─────────────────────────────────────────────────────────
// Mock data
// ─────────────────────────────────────────────────────────
class MockCarpoolData {
  static List<CarpoolTrip> get trips {
    final now = DateTime.now();
    return [
      CarpoolTrip(
        id: 'cp1', driverId: 'drv1',
        driverName: 'Ahmed Samy', driverRating: 4.9,
        vehicleModel: 'Hyundai Tucson 2021', vehiclePlate: 'أ ب ج 9988',
        originCity: 'Cairo', destinationCity: 'Alexandria',
        originLatLng: const TransportLatLng(30.0444, 31.2357),
        destinationLatLng: const TransportLatLng(31.2001, 29.9187),
        departureTime: now.add(const Duration(hours: 2)),
        totalSeats: 3, bookedSeats: 1, pricePerSeat: 150,
        allowLuggage: true, allowPets: false, smokingAllowed: false,
      ),
      CarpoolTrip(
        id: 'cp2', driverId: 'drv2',
        driverName: 'Sara Hassan', driverRating: 4.7,
        vehicleModel: 'Toyota Corolla 2020', vehiclePlate: 'د هـ و 1122',
        originCity: 'Cairo', destinationCity: '6th of October',
        originLatLng: const TransportLatLng(30.0444, 31.2357),
        destinationLatLng: const TransportLatLng(29.9460, 30.9128),
        departureTime: now.add(const Duration(hours: 1)),
        totalSeats: 3, bookedSeats: 2, pricePerSeat: 80,
        allowLuggage: false, allowPets: false, smokingAllowed: false,
      ),
      CarpoolTrip(
        id: 'cp3', driverId: 'drv3',
        driverName: 'Omar Khaled', driverRating: 4.8,
        vehicleModel: 'Kia Sportage 2022', vehiclePlate: 'ز ح ط 5577',
        originCity: 'New Cairo', destinationCity: 'Nasr City',
        originLatLng: const TransportLatLng(30.0311, 31.4724),
        destinationLatLng: const TransportLatLng(30.0626, 31.3419),
        departureTime: now.add(const Duration(minutes: 45)),
        totalSeats: 2, bookedSeats: 0, pricePerSeat: 45,
        allowLuggage: true, allowPets: true, smokingAllowed: false,
      ),
      CarpoolTrip(
        id: 'cp4', driverId: 'drv4',
        driverName: 'Nour Ali', driverRating: 5.0,
        vehicleModel: 'BMW 320i 2023', vehiclePlate: 'ي ك ل 0033',
        originCity: 'Cairo', destinationCity: 'Suez',
        originLatLng: const TransportLatLng(30.0444, 31.2357),
        destinationLatLng: const TransportLatLng(29.9668, 32.5498),
        departureTime: now.add(const Duration(hours: 3, minutes: 30)),
        totalSeats: 3, bookedSeats: 0, pricePerSeat: 200,
        allowLuggage: true, allowPets: false, smokingAllowed: false,
      ),
    ];
  }
}
