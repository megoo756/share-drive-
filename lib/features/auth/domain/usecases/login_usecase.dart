import 'package:share_drive/features/auth/data/repositories/auth_repository.dart';
import 'package:share_drive/features/auth/domain/entities/app_user.dart';
import 'package:share_drive/core/errors/failures.dart';

/// Encapsulates the login business logic.
/// UI calls this — never calls the repository directly.
class LoginUseCase {
  final AuthRepository _repository;
  const LoginUseCase(this._repository);

  Future<Result<AppUser>> call({
    required String email,
    required String password,
  }) async {
    // ── Domain-level validation ───────────────────────
    if (email.trim().isEmpty || password.isEmpty) {
      return Result.error(const UnknownFailure(
          message: 'Email and password are required.'));
    }
    if (!email.contains('@')) {
      return Result.error(const UnknownFailure(
          message: 'Enter a valid email address.'));
    }
    if (password.length < 6) {
      return Result.error(const WeakPasswordFailure());
    }

    // ── Delegate to repository ────────────────────────
    return _repository.login(
      email: email.trim().toLowerCase(),
      password: password,
    );
  }
}
