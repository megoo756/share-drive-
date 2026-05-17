import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const _base = TextStyle(
    fontFamily: 'Inter',
    color: AppColors.textPrimary,
    letterSpacing: 0,
  );

  static final displayLarge = _base.copyWith(fontSize: 32, fontWeight: FontWeight.w800, height: 1.2);
  static final displayMedium = _base.copyWith(fontSize: 26, fontWeight: FontWeight.w700, height: 1.3);

  static final headingLarge  = _base.copyWith(fontSize: 22, fontWeight: FontWeight.w700);
  static final headingMedium = _base.copyWith(fontSize: 18, fontWeight: FontWeight.w600);
  static final headingSmall  = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w600);

  static final bodyLarge  = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5);
  static final bodyMedium = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5);
  static final bodySmall  = _base.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.4);

  static final labelLarge  = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w600);
  static final labelMedium = _base.copyWith(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.3);
  static final labelSmall  = _base.copyWith(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5);

  static final buttonText = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.2);
  static final captionText = _base.copyWith(fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.textSecondary);
}
