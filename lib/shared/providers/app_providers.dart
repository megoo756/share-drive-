import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── Theme ────────────────────────────────────────────────
class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.light) { _load(); }
  static const _key = 'theme_mode';
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (p.getString(_key) == 'dark') state = ThemeMode.dark;
  }
  Future<void> toggle() async {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, state == ThemeMode.dark ? 'dark' : 'light');
  }
  bool get isDark => state == ThemeMode.dark;
}
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) => ThemeNotifier());

// ── Locale ───────────────────────────────────────────────
class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('en')) { _load(); }
  static const _key = 'locale';
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = Locale(p.getString(_key) ?? 'en');
  }
  Future<void> setLocale(String code) async {
    state = Locale(code);
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, code);
  }
  Future<void> toggle() async => setLocale(state.languageCode == 'en' ? 'ar' : 'en');
  bool get isArabic => state.languageCode == 'ar';
}
final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) => LocaleNotifier());

// ── App Mode: Rider / Driver ─────────────────────────────
enum AppMode { rider, driver }

class AppModeNotifier extends StateNotifier<AppMode> {
  AppModeNotifier() : super(AppMode.rider) { _load(); }
  static const _key = 'app_mode';
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = p.getString(_key) == 'driver' ? AppMode.driver : AppMode.rider;
  }
  Future<void> switchTo(AppMode mode) async {
    state = mode;
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, mode.name);
  }
  Future<void> toggle() async =>
      switchTo(state == AppMode.rider ? AppMode.driver : AppMode.rider);
  bool get isDriver => state == AppMode.driver;
  bool get isRider  => state == AppMode.rider;
}
final appModeProvider = StateNotifierProvider<AppModeNotifier, AppMode>((ref) => AppModeNotifier());
final isDriverModeProvider = Provider<bool>((ref) => ref.watch(appModeProvider) == AppMode.driver);

// ── Bottom Nav ───────────────────────────────────────────
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);
