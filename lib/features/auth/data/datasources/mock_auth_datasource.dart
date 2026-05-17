import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:share_drive/features/auth/domain/entities/app_user.dart';
import 'package:share_drive/features/auth/data/repositories/auth_repository.dart';
import 'package:share_drive/core/errors/failures.dart';

/// Mock implementation of [AuthRepository].
/// All data lives in SharedPreferences.
/// To swap to Firebase: create FirebaseAuthRepository implements AuthRepository.
class MockAuthDataSource implements AuthRepository {
  static const _key = 'auth_user_v2';

  // ── Login ─────────────────────────────────────────────
  @override
  Future<Result<AppUser>> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 900));

    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getString(_key);

    AppUser user;
    if (raw != null) {
      try {
        final saved = AppUser.fromMap(jsonDecode(raw));
        // Match by email (mock: any password works for same email)
        user = saved.email == email
            ? saved
            : _newUser(email);
      } catch (_) {
        user = _newUser(email);
      }
    } else {
      user = _newUser(email);
    }

    await _persist(user);
    return Result.success(user);
  }

  // ── Register ──────────────────────────────────────────
  @override
  Future<Result<AppUser>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 900));

    final user = AppUser(
      uid: 'mock_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      phone: phone,
      role: UserRole.none,
      kycStatus: KycStatus.none,
    );

    await _persist(user);
    return Result.success(user);
  }

  // ── Restore session ───────────────────────────────────
  @override
  Future<Result<AppUser?>> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getString(_key);
    if (raw == null) return Result.success(null);
    try {
      return Result.success(AppUser.fromMap(jsonDecode(raw)));
    } catch (_) {
      return Result.success(null);
    }
  }

  // ── Set role ──────────────────────────────────────────
  @override
  Future<Result<AppUser>> setRole(AppUser user, UserRole role) async {
    final updated = user.copyWith(role: role, kycStatus: KycStatus.none);
    await _persist(updated);
    return Result.success(updated);
  }

  // ── Submit KYC ────────────────────────────────────────
  @override
  Future<Result<AppUser>> submitKyc(
    AppUser user, {
    String? vehicleModel,
    String? vehiclePlate,
  }) async {
    // Mark pending
    final pending = user.copyWith(kycStatus: KycStatus.pending);
    await _persist(pending);

    // Mock: auto-approve after 2 seconds
    await Future.delayed(const Duration(seconds: 2));

    final approved = pending.copyWith(
      kycStatus: KycStatus.approved,
      vehicleModel: vehicleModel,
      vehiclePlate: vehiclePlate,
    );
    await _persist(approved);
    return Result.success(approved);
  }

  // ── Toggle online ─────────────────────────────────────
  @override
  Future<Result<AppUser>> toggleOnline(AppUser user) async {
    final updated = user.copyWith(isOnline: !user.isOnline);
    await _persist(updated);
    return Result.success(updated);
  }

  // ── Logout ────────────────────────────────────────────
  @override
  Future<Result<void>> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    return Result.success(null);
  }

  // ── Helpers ───────────────────────────────────────────
  AppUser _newUser(String email) => AppUser(
        uid: 'mock_${DateTime.now().millisecondsSinceEpoch}',
        name: email.split('@').first,
        email: email,
        phone: '',
        role: UserRole.none,
        kycStatus: KycStatus.none,
      );

  Future<void> _persist(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(user.toMap()));
  }
}
