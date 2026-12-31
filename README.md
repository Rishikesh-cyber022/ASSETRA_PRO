# Assetra – Community Asset Register

> **Application ID:** `com.example.assetra`  
> **Platforms:** Android & iOS (Flutter)  
> **Latest Release:** `v1.0.0`  
> **Theme Palette:** Forest Green (`#176B4D`), Mint (`#DDF5E8`), Sage (`#6B8E6E`), Ivory (`#FAF7F0`), Background (`#F7FAF8`), and Gold (`#C9A227`)

---

## 1. Application Name
**Assetra** (`Assetra – Community Asset Register`)

---

## 2. Application ID
- **Android `applicationId` / Namespace:** `com.example.assetra`
- **iOS `PRODUCT_BUNDLE_IDENTIFIER`:** `com.example.assetra`

---

## 3. Application Description
Assetra is an offline-first, mobile-first Community Asset Register and resource stewardship application built with Flutter and Dart. It enables neighborhoods, civic volunteers, and community administrators to catalog shared physical and ecological assets—including water tanks, solar stations, community halls, tool libraries, parks, and emergency kits—map them geographically, track community maintenance needs, coordinate volunteers and neighborhood activities, estimate rainwater capture potential, and inspect live analytics.

---

## 4. Main Features
- **Custom Brand Identity & Logo:** Vector `AssetraLogo` combining the letter **A**, a **location pin**, and a **leaf** in Forest Green and Gold, applied across the **Splash Screen**, **Login Page**, **App Header**, and **Android/iOS Launcher Icons**.
- **Material 3 Design System (Light & Dark):** Forest Green (`#176B4D`), Mint (`#DDF5E8`), Ivory (`#FAF7F0`), Clean White surfaces, and Gold accents with Google Fonts (`Plus Jakarta Sans`), rounded cards, and smooth animations.
- **Splash & Onboarding Experience:** Animated brand splash screen followed by a 4-slide feature onboarding walkthrough.
- **Authentication & Role-Based Access:** Email/password Login, Registration, Forgot/Reset Password, and Guest/Demo access with **Resident**, **Volunteer**, and **Admin** roles.
- **Editable Profiles & Avatars:** Member profile management with neighborhood, skills, availability, image upload, theme selector, and role badge.
- **Main Dashboard:** Live database counts (no fabricated statistics), quick actions, recent activities toggles, and chronological community updates.
- **5-Tab Animated Bottom Navigation:** Smooth animated switching across **Home**, **Assets**, **Community**, **Activities**, and **Profile** with live badge indicators.
- **Community Asset Register (CRUD + Search & Filter):** Modern asset cards with photos/category icons, location coordinates, availability badges, fast multi-token search bar, inline/modal multi-filter controls, and sorting.
- **Interactive Community Map:** `flutter_map` geospatial view displaying category-themed markers, search & availability filtering, recenter bounds fitting, pin selection sheets, and offline-resilient fallback.
- **Community Needs Module:** Priority-ranked resident request submission, 3-step visual status tracking (`Open`, `In Progress`, `Resolved`), summary counters, and modern request cards.
- **Volunteer Management & Activity Tracker:** Searchable volunteer directory (skills, schedule, availability, contact details) and community event tracker with participation toggles.
- **Learning & Guidance Centre + Rainwater Estimator:** Searchable guides plus the preserved Rainwater Catchment & Tank Size Estimator with saved calculation history.
- **Notification Centre & FCM Readiness:** In-app notification feed triggered by asset, request, and activity updates, wired for Firebase Cloud Messaging.
- **Admin Control Centre & Reports:** Role-gated Admin panel to manage users, roles, assets, needs, and events alongside live database charts.
- **Offline-First Caching & Sync Queue:** `SharedPreferences` local caching paired with `connectivity_plus` detection and an automatic pending sync queue.

---

## 5. End Users
- **Residents:** Discover shared community assets, view locations on the map, estimate rainwater harvesting potential, submit neighborhood needs, and join activities.
- **Volunteers:** Maintain an active skills profile, monitor priority needs, inspect and update asset condition/availability, and participate in drives.
- **Administrators:** Govern user roles, moderate registered assets and resident requests, oversee community events, and review analytics reports.

---

## 6. Technologies Used

| Category | Technology / Package |
|---|---|
| **Framework & Language** | Flutter (`3.47.x`), Dart (`^3.10.0`) |
| **State Management** | `flutter_riverpod` (`^2.6.1`) |
| **Navigation** | `go_router` (`^14.6.2`) |
| **UI & Typography** | Material Design 3, `google_fonts` (`^6.2.1`), custom vector `CustomPainter` |
| **Backend & Messaging** | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging` |
| **Mapping** | `flutter_map`, `latlong2` |
| **Media & Storage** | `image_picker`, `shared_preferences`, `connectivity_plus` |
| **Quality & Tooling** | `flutter analyze`, `flutter_test`, `flutter_launcher_icons` |

---

## 7. Technical Flow
1. **Bootstrap (`lib/app.dart`)**: Initializes `FirebaseService` safely (falling back cleanly to offline-first local mode if Firebase config files are not yet supplied), restores theme preference, initializes `ConnectivitySyncController`, and loads cached/cloud state across Auth, Assets, Needs, Volunteers, Activities, Notifications, and Calculator History.
2. **Routing (`lib/routes/app_router.dart`)**: `SplashScreen` routes automatically to `OnboardingScreen` (first run), `LoginScreen`, or the 5-tab `MainShellScreen` (`Home`, `Assets`, `Community`, `Activities`, `Profile`) via `StatefulShellRoute` with smooth branch transitions, while pushed routes handle `/map`, `/needs`, `/volunteers`, `/learning`, `/notifications`, `/reports`, `/admin`, and asset forms/details.
3. **Offline-First Sync (`lib/services/connectivity_sync_service.dart`)**: Every create/update/delete writes immediately to local `SharedPreferences` cache and enqueues a `SyncOperation`. When online and Firebase is configured, operations flush to Cloud Firestore automatically or via manual sync.

---

## 8. Project Structure

```text
Source-Code/lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/app_constants.dart
│   ├── errors/app_failure.dart
│   ├── theme/app_spacing.dart
│   ├── theme/app_theme.dart
│   ├── utils/auth_validators.dart
│   └── widgets/section_header.dart, status_badge.dart
├── features/
│   ├── activities/        # Community event tracker (domain, providers, screens)
│   ├── admin/             # Role-restricted Admin Control Centre
│   ├── assets/            # Community Asset Register CRUD, search, filter, cards, detail, validators
│   ├── auth/              # Auth domain, Firebase/local repository, Login/Register/Recovery
│   ├── dashboard/         # Main Dashboard, Community Hub, Animated Bottom Nav & Shell scaffold
│   ├── learning/          # Searchable Learning Centre + preserved Rainwater Estimator
│   ├── map/               # Interactive geospatial Community Map
│   ├── needs/             # Community Needs submission, 3-step status tracking & request cards
│   ├── notifications/     # Notification Centre & FCM integration
│   ├── profile/           # Editable profile, avatar picker, theme & sync controls
│   ├── reports/           # Live database charts & analytics
│   ├── splash_onboarding/ # Animated Splash & 4-slide Onboarding
│   └── volunteers/        # Volunteer Directory & skill search
├── models/                # Preserved calculation entry model
├── routes/                # GoRouter navigation graph
├── services/              # Firebase, LocalStorage, ConnectivitySync, ImagePicker, Riverpod providers
├── utils/                 # HarvestCalculator utility
└── widgets/               # Custom AssetraLogo, AssetraAppHeader, AnimatedEntrance
```

---

## 9. Firebase Configuration
Assetra safely runs out-of-the-box in **offline-first local mode** without crashing if platform Firebase files are missing. To enable live Firebase Auth, Cloud Firestore, and Cloud Messaging:

1. Create a Firebase project in the [Firebase Console](https://console.firebase.google.com/) and enable:
   - **Authentication** → Email/Password provider
   - **Cloud Firestore** → Production or test database
   - **Cloud Messaging** → Push notifications
2. Install and run FlutterFire CLI inside `Source-Code/`:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
3. Confirm `google-services.json` is placed in `Source-Code/android/app/` and `GoogleService-Info.plist` is placed in `Source-Code/ios/Runner/`.
4. Apply the Google Services plugin in `Source-Code/android/app/build.gradle.kts` (`id("com.google.gms.google-services")`) and rebuild.

---

## 10. Installation and Run Instructions

```bash
# 1. Navigate to the Flutter app folder
cd Source-Code

# 2. Install packages
flutter pub get

# 3. Run static analysis & automated tests
flutter analyze
flutter test

# 4. Run on connected Android device or iOS simulator
flutter run
```

---

## 11. Android APK Build Instructions

```bash
cd Source-Code
flutter build apk --release
```
Copy the generated release binary to `apk/`:
```powershell
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\assetra-1.0.0.apk
```

---

## 12. Screenshots & Brand Assets

| Template Reference | App Icon (`1024x1024`) |
| :---: | :---: |
| ![App Shell](assets/screenshots/01-app-shell.png) | ![Assetra Icon](assets/icon.png) |

---

## Changelog
Every milestone commit is tracked in [CHANGELOG.md](CHANGELOG.md).
