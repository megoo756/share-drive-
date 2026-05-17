import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/features/auth/domain/entities/app_user.dart';
import 'package:share_drive/features/trip/presentation/providers/trip_provider.dart';
import 'package:share_drive/shared/widgets/main_shell.dart';

// ── Auth screens ──────────────────────────────────────────
import 'package:share_drive/features/auth/presentation/screens/splash_screen.dart';
import 'package:share_drive/features/auth/presentation/screens/login_screen.dart';
import 'package:share_drive/features/auth/presentation/screens/register_screen.dart';
import 'package:share_drive/features/auth/presentation/screens/role_selection_screen.dart';
import 'package:share_drive/features/auth/presentation/screens/kyc_screen.dart';

// ── Trip/ride screens ─────────────────────────────────────
import 'package:share_drive/features/passenger/presentation/screens/request_ride_screen.dart';
import 'package:share_drive/features/passenger/presentation/screens/waiting_for_driver_screen.dart';
import 'package:share_drive/features/driver/presentation/screens/ride_requests_screen.dart';
import 'package:share_drive/features/trip/presentation/screens/active_trip_screen.dart';
import 'package:share_drive/features/trip/presentation/screens/trip_completed_screen.dart';
import 'package:share_drive/features/rating/presentation/screens/rating_screen.dart';

// ── Transport screens ─────────────────────────────────────
import 'package:share_drive/features/transport/bus/presentation/screens/bus_home_screen.dart';
import 'package:share_drive/features/transport/carpool/presentation/screens/carpool_home_screen.dart';
import 'package:share_drive/features/transport/car/presentation/screens/car_ride_screen.dart';

// ── Secondary screens ─────────────────────────────────────
import 'package:share_drive/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:share_drive/features/profile/presentation/screens/profile_screen.dart';
import 'package:share_drive/features/chat/presentation/screens/chat_screen.dart';

// ─────────────────────────────────────────────────────────
// Route constants
// ─────────────────────────────────────────────────────────
class AppRoutes {
  AppRoutes._();

  // Auth
  static const splash        = '/';
  static const login         = '/login';
  static const register      = '/register';
  static const roleSelection = '/role-selection';
  static const kyc           = '/kyc';

  // Main shell (bottom nav)
  static const shell         = '/home';

  // Ride flow
  static const requestRide      = '/passenger/request';
  static const waitingForDriver = '/passenger/waiting';
  static const rideRequests     = '/driver/requests';
  static const activeTrip       = '/trip/active';
  static const tripCompleted    = '/trip/completed';
  static const rating           = '/rating';

  // Transport
  static const busHome      = '/transport/bus';
  static const scooterHome  = '/transport/scooter';
  static const carpoolHome  = '/transport/carpool';
  static const carRideScreen = '/transport/car/ride';
  static const transportHub = '/transport';

  // Secondary
  static const notificationsScreen = '/notifications';
  static const profileScreen       = '/profile';
  static const chatScreen          = '/chat';
  static const walletScreen        = '/wallet';

  // Legacy compat (passenger/driver home now handled by shell tabs)
  static const passengerHome = '/home';
  static const driverHome    = '/home';
}

// ─────────────────────────────────────────────────────────
// Router provider
// ─────────────────────────────────────────────────────────
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  final trip      = ref.watch(tripProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    refreshListenable: _AuthStateListenable(ref),

    redirect: (context, state) {
      final loc = state.matchedLocation;

      if (loc == AppRoutes.splash) return null;
      if (authState.status == AuthStatus.unknown) return AppRoutes.splash;

      // Not authenticated
      if (authState.status == AuthStatus.unauthenticated) {
        if (loc == AppRoutes.login || loc == AppRoutes.register) return null;
        return AppRoutes.login;
      }

      // Needs role selection
      if (authState.needsRoleSelection) {
        if (loc == AppRoutes.roleSelection) return null;
        return AppRoutes.roleSelection;
      }

      // Needs KYC
      if (authState.needsKyc || authState.user?.kycStatus == KycStatus.pending) {
        if (loc == AppRoutes.kyc) return null;
        return AppRoutes.kyc;
      }

      // Block auth screens after onboarding
      final authScreens = [AppRoutes.login, AppRoutes.register,
                           AppRoutes.roleSelection, AppRoutes.kyc, AppRoutes.splash];
      if (authScreens.contains(loc)) return AppRoutes.shell;

      // Active trip redirect for passengers
      if (trip != null && trip.isActive) {
        if (loc == AppRoutes.shell) return AppRoutes.waitingForDriver;
      }

      return null;
    },

    routes: [
      // ── Auth ─────────────────────────────────────────
      GoRoute(path: AppRoutes.splash,        builder: (_, __) => const SplashScreen()),
      GoRoute(path: AppRoutes.login,         builder: (_, __) => const LoginScreen()),
      GoRoute(path: AppRoutes.register,      builder: (_, __) => const RegisterScreen()),
      GoRoute(path: AppRoutes.roleSelection, builder: (_, __) => const RoleSelectionScreen()),
      GoRoute(path: AppRoutes.kyc,           builder: (_, __) => const KycScreen()),

      // ── Main Shell (5-tab bottom nav) ────────────────
      GoRoute(path: AppRoutes.shell, builder: (_, __) => const MainShell()),

      // ── Ride flow ────────────────────────────────────
      GoRoute(path: AppRoutes.requestRide,      builder: (_, __) => const RequestRideScreen()),
      GoRoute(path: AppRoutes.waitingForDriver, builder: (_, __) => const WaitingForDriverScreen()),
      GoRoute(path: AppRoutes.rideRequests,     builder: (_, __) => const RideRequestsScreen()),
      GoRoute(path: AppRoutes.activeTrip,       builder: (_, __) => const ActiveTripScreen()),
      GoRoute(path: AppRoutes.tripCompleted,    builder: (_, __) => const TripCompletedScreen()),
      GoRoute(
        path: AppRoutes.rating,
        builder: (_, state) => RatingScreen(
          tripId: state.uri.queryParameters['tripId'] ?? '',
        ),
      ),

      // ── Transport ────────────────────────────────────
      GoRoute(path: AppRoutes.busHome,     builder: (_, __) => const BusHomeScreen()),
      GoRoute(path: AppRoutes.carpoolHome, builder: (_, __) => const CarpoolHomeScreen()),
      GoRoute(
        path: AppRoutes.carRideScreen,
        builder: (_, state) {
          final q = state.uri.queryParameters;
          return CarRideScreen(
            pickupAddress:      q['pickup']      ?? '',
            destinationAddress: q['destination'] ?? '',
            pickupLat:   double.tryParse(q['pickupLat']  ?? '') ?? 0,
            pickupLng:   double.tryParse(q['pickupLng']  ?? '') ?? 0,
            destLat:     double.tryParse(q['destLat']    ?? '') ?? 0,
            destLng:     double.tryParse(q['destLng']    ?? '') ?? 0,
            distanceKm:  double.tryParse(q['distance']   ?? '') ?? 0,
            durationMin: int.tryParse(q['duration']      ?? '') ?? 0,
          );
        },
      ),

      // ── Secondary ────────────────────────────────────
      GoRoute(path: AppRoutes.notificationsScreen, builder: (_, __) => const NotificationsScreen()),
      GoRoute(path: AppRoutes.profileScreen,       builder: (_, __) => const ProfileScreen()),
      GoRoute(path: AppRoutes.chatScreen,          builder: (_, __) => const ChatScreen()),
    ],

    errorBuilder: (_, state) => Scaffold(
      body: Center(child: Text('Route not found: ${state.uri}')),
    ),
  );
});

// ─────────────────────────────────────────────────────────
class _AuthStateListenable extends ChangeNotifier {
  _AuthStateListenable(Ref ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
    ref.listen(tripProvider, (_, __) => notifyListeners());
  }
}
