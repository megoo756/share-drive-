import 'package:share_drive/features/auth/domain/entities/app_user.dart';
import 'package:share_drive/core/errors/failures.dart';

/// Abstract contract for auth operations.
/// The UI/state layer depends on THIS — not on any concrete implementation.
/// Swap mock → Firebase by replacing MockAuthRepository with FirebaseAuthRepository.
abstract class AuthRepository {
  /// Login with email + password.
  Future<Result<AppUser>> login({
    required String email,
    required String password,
  });

  /// Register a new user.
  Future<Result<AppUser>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });

  /// Restore persisted session from local storage.
  Future<Result<AppUser?>> restoreSession();

  /// Set the user's role (passenger / driver).
  Future<Result<AppUser>> setRole(AppUser user, UserRole role);

  /// Submit KYC documents.
  Future<Result<AppUser>> submitKyc(
    AppUser user, {
    String? vehicleModel,
    String? vehiclePlate,
  });

  /// Toggle driver online/offline status.
  Future<Result<AppUser>> toggleOnline(AppUser user);

  /// Clear session / logout.
  Future<Result<void>> logout();
}
