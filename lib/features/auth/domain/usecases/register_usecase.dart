import 'package:share_drive/features/auth/data/repositories/auth_repository.dart';
import 'package:share_drive/features/auth/domain/entities/app_user.dart';
import 'package:share_drive/core/errors/failures.dart';

/// Encapsulates the registration business logic.
class RegisterUseCase {
  final AuthRepository _repository;
  const RegisterUseCase(this._repository);

  Future<Result<AppUser>> call({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    // ── Domain-level validation ───────────────────────
    if (name.trim().length < 2) {
      return Result.error(
          const UnknownFailure(message: 'Enter your full name.'));
    }
    if (!email.contains('@')) {
      return Result.error(
          const UnknownFailure(message: 'Enter a valid email address.'));
    }
    if (phone.replaceAll(RegExp(r'\D'), '').length < 10) {
      return Result.error(
          const UnknownFailure(message: 'Enter a valid phone number.'));
    }
    if (password.length < 6) {
      return Result.error(const WeakPasswordFailure());
    }
    if (password != confirmPassword) {
      return Result.error(
          const UnknownFailure(message: 'Passwords do not match.'));
    }

    // ── Delegate to repository ────────────────────────
    return _repository.register(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      password: password,
    );
  }
}
