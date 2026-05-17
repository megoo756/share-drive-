import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_drive/features/auth/domain/entities/app_user.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final AppUser? user;
  final String? error;
  final bool isLoading;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.user, this.error, this.isLoading = false,
  });

  bool get isAuthenticated     => status == AuthStatus.authenticated;
  bool get needsRoleSelection  => isAuthenticated && user?.role == UserRole.none;
  bool get needsKyc            => isAuthenticated && user?.role != UserRole.none && user?.kycStatus == KycStatus.none;
  bool get isReady             => isAuthenticated && user?.kycStatus == KycStatus.approved;

  AuthState copyWith({AuthStatus? status, AppUser? user, String? error, bool? isLoading}) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        error: error,
        isLoading: isLoading ?? this.isLoading,
      );
}

// ─────────────────────────────────────────────────────────
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) { _restore(); }

  static const _key = 'auth_user_v3';

  Future<void> _restore() async {
    final p   = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw != null) {
      try {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: AppUser.fromMap(jsonDecode(raw)),
        );
      } catch (_) {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } else {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> _persist(AppUser u) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(u.toMap()));
  }

  Future<void> _clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
  }

  // ── Phone OTP (mock) ──────────────────────────────────
  Future<String?> sendOtp(String phone) async {
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(milliseconds: 800));
    state = state.copyWith(isLoading: false);
    // Mock: always succeeds, OTP is "123456"
    return null; // null = success
  }

  Future<void> verifyOtp({
    required String phone,
    required String otp,
    String? name,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(milliseconds: 700));

    if (otp != '123456') {
      state = state.copyWith(isLoading: false, error: 'Invalid OTP. Use 123456');
      return;
    }

    // Check if existing user
    final p   = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    AppUser user;

    if (raw != null) {
      try {
        final saved = AppUser.fromMap(jsonDecode(raw));
        user = saved.phone == phone ? saved : _newUser(phone, name);
      } catch (_) {
        user = _newUser(phone, name);
      }
    } else {
      user = _newUser(phone, name);
    }

    await _persist(user);
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  // ── Google login (mock) ───────────────────────────────
  Future<void> loginWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(milliseconds: 1000));

    final user = AppUser(
      uid: 'google_${DateTime.now().millisecondsSinceEpoch}',
      name: 'Google User',
      phone: '', // phone required - prompt after
      email: 'user@gmail.com',
      authMethod: AuthMethod.google,
      role: UserRole.none,
      kycStatus: KycStatus.none,
    );

    await _persist(user);
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  // ── Legacy email login (mock) ─────────────────────────
  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(milliseconds: 800));

    if (!email.contains('@') || password.length < 6) {
      state = state.copyWith(isLoading: false, error: 'Invalid credentials');
      return;
    }

    final user = _newUser('', email.split('@').first)
        .copyWith(email: email, phone: '01000000000');
    await _persist(user);
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  Future<void> register({
    required String name, required String email,
    required String phone, required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(milliseconds: 800));
    final user = AppUser(
      uid: 'mock_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(), email: email.trim(),
      phone: phone.trim(), role: UserRole.none, kycStatus: KycStatus.none,
    );
    await _persist(user);
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  // ── Role / KYC ────────────────────────────────────────
  Future<void> setRole(UserRole role) async {
    final u = state.user!.copyWith(role: role, kycStatus: KycStatus.none);
    await _persist(u);
    state = state.copyWith(user: u);
  }

  Future<void> submitKyc({String? vehicleModel, String? vehiclePlate}) async {
    final pending = state.user!.copyWith(kycStatus: KycStatus.pending);
    await _persist(pending);
    state = state.copyWith(user: pending);
    await Future.delayed(const Duration(seconds: 2));
    final approved = pending.copyWith(
      kycStatus: KycStatus.approved,
      vehicleModel: vehicleModel, vehiclePlate: vehiclePlate,
      canDrive: vehicleModel != null,
    );
    await _persist(approved);
    state = state.copyWith(user: approved);
  }

  Future<void> toggleOnline() async {
    final u = state.user!.copyWith(isOnline: !state.user!.isOnline);
    await _persist(u);
    state = state.copyWith(user: u);
  }

  Future<void> updateUser(AppUser updated) async {
    await _persist(updated);
    state = state.copyWith(user: updated);
  }

  Future<void> logout() async {
    await _clear();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  AppUser _newUser(String phone, [String? name]) => AppUser(
    uid: 'mock_${DateTime.now().millisecondsSinceEpoch}',
    name: name ?? phone,
    phone: phone,
    role: UserRole.none,
    kycStatus: KycStatus.none,
  );
}

// ─────────────────────────────────────────────────────────
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);

final currentUserProvider = Provider<AppUser?>(
  (ref) => ref.watch(authProvider).user,
);

final isDriverProvider = Provider<bool>(
  (ref) => ref.watch(authProvider).user?.isDriver ?? false,
);
