import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  final _phoneCtrl = TextEditingController();
  final _otpCtrl   = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();

  bool _otpSent = false;
  final bool _showEmail = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _phoneCtrl.dispose(); _otpCtrl.dispose();
    _emailCtrl.dispose(); _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (_phoneCtrl.text.trim().length < 10) {
      _showErr('Enter a valid phone number');
      return;
    }
    final err = await ref.read(authProvider.notifier).sendOtp(_phoneCtrl.text.trim());
    if (err != null) { _showErr(err); return; }
    setState(() => _otpSent = true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OTP sent! Use 123456 for testing'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _verifyOtp() async {
    await ref.read(authProvider.notifier).verifyOtp(
      phone: _phoneCtrl.text.trim(),
      otp: _otpCtrl.text.trim(),
    );
    if (!mounted) return;
    final err = ref.read(authProvider).error;
    if (err != null) _showErr(err);
  }

  Future<void> _loginEmail() async {
    await ref.read(authProvider.notifier).login(
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
    );
    if (!mounted) return;
    final err = ref.read(authProvider).error;
    if (err != null) _showErr(err);
  }

  Future<void> _googleLogin() async {
    await ref.read(authProvider.notifier).loginWithGoogle();
  }

  void _showErr(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authProvider).isLoading;
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColorsDark.background : AppColors.background;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: LoadingOverlay(
          isLoading: isLoading,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 48),

                // ── Logo ───────────────────────────────
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.35),
                        blurRadius: 20, offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.directions_car_rounded,
                      size: 40, color: Colors.white),
                ),
                const SizedBox(height: 20),
                Text('Share Drive', style: AppTextStyles.displayMedium),
                Text('Move smarter, together',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: isDark ? AppColorsDark.textSecondary : AppColors.textSecondary,
                    )),
                const SizedBox(height: 36),

                // ── Tab bar ────────────────────────────
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColorsDark.surface : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? AppColorsDark.border : AppColors.border,
                    ),
                  ),
                  child: TabBar(
                    controller: _tabCtrl,
                    indicator: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    labelColor: Colors.white,
                    unselectedLabelColor: isDark ? AppColorsDark.textSecondary : AppColors.textSecondary,
                    labelStyle: AppTextStyles.labelLarge,
                    tabs: const [
                      Tab(text: '📱  Phone'),
                      Tab(text: '✉️  Email'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── Phone tab ──────────────────────────
                if (_tabCtrl.index == 0) ...[
                  if (!_otpSent) ...[
                    AppTextField(
                      label: 'Phone Number',
                      hint: '01xxxxxxxxx',
                      prefixIcon: Icons.phone_rounded,
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Send OTP',
                      icon: Icons.sms_rounded,
                      onPressed: isLoading ? null : _sendOtp,
                      isLoading: isLoading,
                    ),
                  ] else ...[
                    // OTP entered
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.success.withOpacity(0.3)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.check_circle_outline_rounded,
                            color: AppColors.success, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'OTP sent to ${_phoneCtrl.text}',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.success),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _otpSent = false),
                          child: Text('Change',
                              style: AppTextStyles.labelSmall
                                  .copyWith(color: AppColors.primary)),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    // OTP input boxes
                    _OtpInput(controller: _otpCtrl),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Verify OTP',
                      icon: Icons.verified_rounded,
                      onPressed: isLoading ? null : _verifyOtp,
                      isLoading: isLoading,
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: _sendOtp,
                      child: const Text('Resend OTP'),
                    ),
                  ],
                ],

                // ── Email tab ──────────────────────────
                if (_tabCtrl.index == 1) ...[
                  AppTextField(
                    label: 'Email',
                    hint: 'you@example.com',
                    prefixIcon: Icons.email_outlined,
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Password',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    controller: _passCtrl,
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Sign In',
                    onPressed: isLoading ? null : _loginEmail,
                    isLoading: isLoading,
                  ),
                ],

                const SizedBox(height: 20),
                _Divider(),
                const SizedBox(height: 16),

                // ── Google button ──────────────────────
                _GoogleBtn(onTap: isLoading ? null : _googleLogin),
                const SizedBox(height: 20),

                // ── Register link ──────────────────────
                GestureDetector(
                  onTap: () => context.go(AppRoutes.register),
                  child: RichText(
                    text: TextSpan(
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isDark ? AppColorsDark.textSecondary : AppColors.textSecondary,
                      ),
                      children: const [
                        TextSpan(text: "Don't have an account? "),
                        TextSpan(
                          text: 'Create one',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _OtpInput extends StatelessWidget {
  final TextEditingController controller;
  const _OtpInput({required this.controller});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      maxLength: 6,
      style: AppTextStyles.headingLarge.copyWith(
        letterSpacing: 12,
        color: isDark ? AppColorsDark.textPrimary : AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        counterText: '',
        hintText: '------',
        hintStyle: AppTextStyles.headingLarge.copyWith(
          letterSpacing: 12,
          color: isDark ? AppColorsDark.textHint : AppColors.textHint,
        ),
        filled: true,
        fillColor: isDark ? AppColorsDark.surfaceAlt : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: isDark ? AppColorsDark.border : AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: isDark ? AppColorsDark.border : AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(children: [
      Expanded(child: Divider(color: isDark ? AppColorsDark.divider : AppColors.divider)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text('or',
            style: AppTextStyles.bodySmall.copyWith(
              color: isDark ? AppColorsDark.textHint : AppColors.textHint,
            )),
      ),
      Expanded(child: Divider(color: isDark ? AppColorsDark.divider : AppColors.divider)),
    ]);
  }
}

class _GoogleBtn extends StatelessWidget {
  final VoidCallback? onTap;
  const _GoogleBtn({this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? AppColorsDark.surface : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppColorsDark.border : AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Google G icon (colored)
            Container(
              width: 24, height: 24,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: const Center(
                child: Text('G',
                    style: TextStyle(
                      color: Color(0xFF4285F4),
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    )),
              ),
            ),
            const SizedBox(width: 12),
            Text('Continue with Google',
                style: AppTextStyles.labelLarge.copyWith(
                  color: isDark ? AppColorsDark.textPrimary : AppColors.textPrimary,
                )),
          ],
        ),
      ),
    );
  }
}
