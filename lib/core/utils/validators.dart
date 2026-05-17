/// Central validation class.
/// All validators return null on success, error string on failure.
/// Compatible with Flutter's FormField validator signature.
class Validators {
  Validators._();

  // ── Email ─────────────────────────────────────────────
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final regex = RegExp(r'^[\w\-\.+]+@[\w\-]+\.[a-zA-Z]{2,}$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  // ── Password ──────────────────────────────────────────
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  // ── Name ──────────────────────────────────────────────
  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Full name is required';
    if (value.trim().length < 2) return 'Name is too short';
    if (value.trim().length > 60) return 'Name is too long';
    return null;
  }

  // ── Phone ─────────────────────────────────────────────
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return 'Enter a valid phone number';
    if (digits.length > 15) return 'Phone number is too long';
    return null;
  }

  // ── Egyptian phone ────────────────────────────────────
  static String? egyptianPhone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    final digits = value.replaceAll(RegExp(r'\D'), '');
    // Egyptian mobile: 01x-xxxxxxxx (11 digits starting with 010/011/012/015)
    if (!RegExp(r'^(010|011|012|015)\d{8}$').hasMatch(digits)) {
      return 'Enter a valid Egyptian mobile number (01x-xxxxxxxx)';
    }
    return null;
  }

  // ── Vehicle ───────────────────────────────────────────
  static String? vehicleModel(String? value) {
    if (value == null || value.trim().isEmpty) return 'Vehicle model is required';
    if (value.trim().length < 3) return 'Enter a valid vehicle model';
    return null;
  }

  static String? licensePlate(String? value) {
    if (value == null || value.trim().isEmpty) return 'License plate is required';
    if (value.trim().length < 3) return 'Enter a valid license plate';
    return null;
  }

  // ── Generic required ──────────────────────────────────
  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  // ── Number ───────────────────────────────────────────
  static String? positiveNumber(String? value, {String fieldName = 'Value'}) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    final n = double.tryParse(value.trim());
    if (n == null) return 'Enter a valid number';
    if (n <= 0) return '$fieldName must be greater than 0';
    return null;
  }

  // ── Minimum amount ────────────────────────────────────
  static String? minimumAmount(String? value, {double min = 10}) {
    if (value == null || value.trim().isEmpty) return 'Amount is required';
    final n = double.tryParse(value.trim());
    if (n == null) return 'Enter a valid amount';
    if (n < min) return 'Minimum amount is ${min.toStringAsFixed(0)} EGP';
    return null;
  }

  // ── Compose validators ────────────────────────────────
  /// Runs multiple validators and returns the first error found.
  static String? compose(String? value, List<String? Function(String?)> validators) {
    for (final v in validators) {
      final error = v(value);
      if (error != null) return error;
    }
    return null;
  }
}
