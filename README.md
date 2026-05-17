# 🚗 Share Drive — MVP

Hybrid Smart Mobility Platform built with Flutter + Riverpod + GoRouter.

---

## 🚀 Quick Start (Windows)

### Step 1 — Fix symlinks (first time only)
Double-click `fix_windows_symlinks.bat` OR run in terminal:
```bat
fix_windows_symlinks.bat
```

### Step 2 — Get packages
```bash
flutter pub get
```

### Step 3 — Run
```bash
flutter run
```

---

## 📋 Prerequisites

- Flutter SDK 3.x (stable) — [Install](https://flutter.dev/docs/get-started/install)
- Android Studio / VS Code with Flutter extension
- Android emulator or physical device

---

## 🗂️ Project Structure

```
lib/
├── main.dart                    # Entry point
├── app.dart                     # MaterialApp + theme + router
├── core/
│   ├── constants/               # Colors, text styles, strings
│   ├── errors/                  # Failure types + Result<T>
│   ├── router/                  # GoRouter — single router, all routes
│   ├── state/                   # AuthState (Riverpod)
│   ├── theme/                   # AppTheme (Material 3)
│   └── utils/                   # Validators, LocationUtils
├── features/
│   ├── auth/                    # Login, Register, Role, KYC
│   ├── passenger/               # Home, RequestRide, WaitingForDriver
│   ├── driver/                  # Home, RideRequests, AcceptRide
│   ├── trip/                    # ActiveTrip, TripCompleted
│   ├── rating/                  # Rate driver
│   ├── chat/                    # In-trip chat
│   ├── wallet/                  # Balance, TopUp, Transactions
│   ├── notifications/           # Notification list
│   ├── profile/                 # User profile + settings
│   └── transport/
│       ├── car/                 # Fare tiers (Economy/Comfort/XL)
│       ├── bus/                 # Routes + Schedule + Booking
│       ├── scooter/             # Nearby scooters + Rental
│       └── carpool/             # Search + Book seats
└── shared/
    ├── widgets/                 # AppButton, MapWidget, SharedWidgets
    └── models/                  # ApiResponse<T>
```

---

## 🔑 App Flow

```
Launch → Splash (checks session)
  ↓
Login / Register
  ↓
Role Selection (Passenger / Driver)
  ↓
KYC Verification (mock auto-approve)
  ↓
  ├── PASSENGER → Home Map
  │     ↓ Request Ride → Pick locations → Confirm
  │     ↓ Waiting (6s mock) → Driver accepts
  │     ↓ Active Trip (chat, SOS, progress)
  │     ↓ Trip Complete → Rate Driver
  │
  └── DRIVER → Dashboard (Online/Offline toggle)
        ↓ View Ride Requests → Accept
        ↓ Navigate to pickup → Mark Arrived → Start Trip
        ↓ Complete Trip → Earnings summary
```

---

## ⚙️ Configuration

### Google Maps (Optional for MVP)
1. Get API key from [Google Cloud Console](https://console.cloud.google.com)
2. Android: Replace `YOUR_GOOGLE_MAPS_API_KEY` in `AndroidManifest.xml`
3. iOS: Add key to `AppDelegate.swift`

### Firebase (Phase 2)
Replace `MockAuthDataSource` with `FirebaseAuthRepository` — same interface, no UI changes needed.

---

## 📦 Tech Stack

| Layer | Tech |
|---|---|
| UI | Flutter 3.x + Material 3 |
| State | Riverpod 2.x |
| Navigation | GoRouter 13.x |
| Local storage | SharedPreferences + Hive |
| Maps | google_maps_flutter (placeholder) |
| Auth | Mock (→ Firebase ready) |

---

## 🧪 Test Login

Any email + password (6+ chars) works in mock mode.

- Email: `test@test.com`
- Password: `123456`
