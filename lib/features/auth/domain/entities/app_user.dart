enum UserRole { passenger, driver, none }
enum KycStatus { none, pending, approved }
enum AuthMethod { phone, google, apple }

class AppUser {
  final String uid;
  final String name;
  final String phone;
  final String? email;
  final String? photoUrl;
  final AuthMethod authMethod;
  final UserRole role;
  final bool canDrive;
  final bool canRide;
  final KycStatus kycStatus;
  final double rating;
  final int totalTrips;
  final String? vehicleModel;
  final String? vehiclePlate;
  final String? vehicleColor;
  final bool isOnline;
  final double walletBalance;
  final String language;
  final bool isDarkMode;

  const AppUser({
    required this.uid,
    required this.name,
    required this.phone,
    this.email,
    this.photoUrl,
    this.authMethod = AuthMethod.phone,
    this.role = UserRole.none,
    this.canDrive = false,
    this.canRide = true,
    this.kycStatus = KycStatus.none,
    this.rating = 5.0,
    this.totalTrips = 0,
    this.vehicleModel,
    this.vehiclePlate,
    this.vehicleColor,
    this.isOnline = false,
    this.walletBalance = 0.0,
    this.language = 'en',
    this.isDarkMode = false,
  });

  AppUser copyWith({
    String? name, String? phone, String? email, String? photoUrl,
    AuthMethod? authMethod, UserRole? role, bool? canDrive, bool? canRide,
    KycStatus? kycStatus, double? rating, int? totalTrips,
    String? vehicleModel, String? vehiclePlate, String? vehicleColor,
    bool? isOnline, double? walletBalance, String? language, bool? isDarkMode,
  }) => AppUser(
    uid: uid,
    name: name ?? this.name, phone: phone ?? this.phone,
    email: email ?? this.email, photoUrl: photoUrl ?? this.photoUrl,
    authMethod: authMethod ?? this.authMethod, role: role ?? this.role,
    canDrive: canDrive ?? this.canDrive, canRide: canRide ?? this.canRide,
    kycStatus: kycStatus ?? this.kycStatus, rating: rating ?? this.rating,
    totalTrips: totalTrips ?? this.totalTrips,
    vehicleModel: vehicleModel ?? this.vehicleModel,
    vehiclePlate: vehiclePlate ?? this.vehiclePlate,
    vehicleColor: vehicleColor ?? this.vehicleColor,
    isOnline: isOnline ?? this.isOnline,
    walletBalance: walletBalance ?? this.walletBalance,
    language: language ?? this.language, isDarkMode: isDarkMode ?? this.isDarkMode,
  );

  bool get isDriver    => role == UserRole.driver;
  bool get isPassenger => role == UserRole.passenger || role == UserRole.none;
  bool get isKycApproved => kycStatus == KycStatus.approved;
  bool get hasVehicle  => vehicleModel != null && vehiclePlate != null;
  String get displayName => name.isNotEmpty ? name : phone;

  Map<String, dynamic> toMap() => {
    'uid': uid, 'name': name, 'phone': phone, 'email': email, 'photoUrl': photoUrl,
    'authMethod': authMethod.name, 'role': role.name, 'canDrive': canDrive,
    'canRide': canRide, 'kycStatus': kycStatus.name, 'rating': rating,
    'totalTrips': totalTrips, 'vehicleModel': vehicleModel, 'vehiclePlate': vehiclePlate,
    'vehicleColor': vehicleColor, 'isOnline': isOnline, 'walletBalance': walletBalance,
    'language': language, 'isDarkMode': isDarkMode,
  };

  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
    uid: m['uid'] ?? '', name: m['name'] ?? '', phone: m['phone'] ?? '',
    email: m['email'], photoUrl: m['photoUrl'],
    authMethod: AuthMethod.values.firstWhere((a) => a.name == m['authMethod'], orElse: () => AuthMethod.phone),
    role: UserRole.values.firstWhere((r) => r.name == m['role'], orElse: () => UserRole.none),
    canDrive: m['canDrive'] ?? false, canRide: m['canRide'] ?? true,
    kycStatus: KycStatus.values.firstWhere((k) => k.name == m['kycStatus'], orElse: () => KycStatus.none),
    rating: (m['rating'] as num?)?.toDouble() ?? 5.0,
    totalTrips: m['totalTrips'] ?? 0,
    vehicleModel: m['vehicleModel'], vehiclePlate: m['vehiclePlate'],
    vehicleColor: m['vehicleColor'], isOnline: m['isOnline'] ?? false,
    walletBalance: (m['walletBalance'] as num?)?.toDouble() ?? 0.0,
    language: m['language'] ?? 'en', isDarkMode: m['isDarkMode'] ?? false,
  );
}
