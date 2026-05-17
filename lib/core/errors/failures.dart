/// Base failure class — every error in the app maps to a Failure.
/// This decouples UI from exception types (SocketException, Firebase errors, etc.)
abstract class Failure {
  final String message;
  final String? code;
  const Failure({required this.message, this.code});

  @override
  String toString() => 'Failure(code: $code, message: $message)';
}

// ── Auth failures ─────────────────────────────────────────
class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure()
      : super(message: 'Invalid email or password.', code: 'auth/invalid-credentials');
}

class UserNotFoundFailure extends Failure {
  const UserNotFoundFailure()
      : super(message: 'No account found with this email.', code: 'auth/user-not-found');
}

class EmailAlreadyInUseFailure extends Failure {
  const EmailAlreadyInUseFailure()
      : super(message: 'An account already exists with this email.', code: 'auth/email-already-in-use');
}

class WeakPasswordFailure extends Failure {
  const WeakPasswordFailure()
      : super(message: 'Password must be at least 6 characters.', code: 'auth/weak-password');
}

class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure()
      : super(message: 'Your session has expired. Please sign in again.', code: 'auth/session-expired');
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure()
      : super(message: 'You are not authorized to perform this action.', code: 'auth/unauthorized');
}

// ── Network failures ──────────────────────────────────────
class NetworkFailure extends Failure {
  const NetworkFailure()
      : super(message: 'No internet connection. Please check your network.', code: 'network/no-connection');
}

class TimeoutFailure extends Failure {
  const TimeoutFailure()
      : super(message: 'Request timed out. Please try again.', code: 'network/timeout');
}

class ServerFailure extends Failure {
  const ServerFailure({String? message, String? code})
      : super(
          message: message ?? 'A server error occurred. Please try again.',
          code: code ?? 'server/error',
        );
}

// ── Trip failures ─────────────────────────────────────────
class TripNotFoundFailure extends Failure {
  const TripNotFoundFailure()
      : super(message: 'Trip not found or has been cancelled.', code: 'trip/not-found');
}

class NoDriversAvailableFailure extends Failure {
  const NoDriversAvailableFailure()
      : super(message: 'No drivers available in your area. Please try again shortly.', code: 'trip/no-drivers');
}

class TripAlreadyActiveFailure extends Failure {
  const TripAlreadyActiveFailure()
      : super(message: 'You already have an active trip.', code: 'trip/already-active');
}

class CancelNotAllowedFailure extends Failure {
  const CancelNotAllowedFailure()
      : super(message: 'This trip cannot be cancelled at this stage.', code: 'trip/cancel-not-allowed');
}

// ── Location failures ─────────────────────────────────────
class LocationPermissionDeniedFailure extends Failure {
  const LocationPermissionDeniedFailure()
      : super(message: 'Location permission denied. Please enable it in settings.', code: 'location/permission-denied');
}

class LocationServiceDisabledFailure extends Failure {
  const LocationServiceDisabledFailure()
      : super(message: 'Location services are disabled. Please enable GPS.', code: 'location/service-disabled');
}

class LocationUnavailableFailure extends Failure {
  const LocationUnavailableFailure()
      : super(message: 'Unable to get your location. Please try again.', code: 'location/unavailable');
}

// ── Wallet failures ───────────────────────────────────────
class InsufficientBalanceFailure extends Failure {
  const InsufficientBalanceFailure()
      : super(message: 'Insufficient wallet balance.', code: 'wallet/insufficient-balance');
}

class PaymentFailure extends Failure {
  const PaymentFailure({String? message})
      : super(message: message ?? 'Payment failed. Please try again.', code: 'wallet/payment-failed');
}

// ── Storage / local failures ──────────────────────────────
class CacheFailure extends Failure {
  const CacheFailure()
      : super(message: 'Local storage error. Please restart the app.', code: 'cache/error');
}

// ── Generic ───────────────────────────────────────────────
class UnknownFailure extends Failure {
  const UnknownFailure({String? message})
      : super(message: message ?? 'Something went wrong. Please try again.', code: 'unknown');
}

// ─────────────────────────────────────────────────────────
// Result type — used in repositories/usecases
// Avoids throwing exceptions across layers
// ─────────────────────────────────────────────────────────
class Result<T> {
  final T? data;
  final Failure? failure;

  const Result._({this.data, this.failure});

  factory Result.success(T data) => Result._(data: data);
  factory Result.error(Failure failure) => Result._(failure: failure);

  bool get isSuccess => failure == null;
  bool get isError   => failure != null;

  /// Run [onSuccess] or [onError] depending on result.
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onError,
  }) {
    if (isSuccess) return onSuccess(data as T);
    return onError(failure!);
  }
}
