/// Core brand constants, domain lists, and learning/Firebase setup references.
abstract final class AppConstants {
  static const String appName = 'Assetra';
  static const String appTitle = 'Assetra – Community Asset Register';
  static const String applicationId = 'com.example.assetra';
  static const String appTagline = 'Community Asset Register & Eco-Intelligence';
  static const String versionLabel = '1.0.0';

  // Default map center used when adding or exploring local community pins.
  static const double defaultLatitude = 11.0168;
  static const double defaultLongitude = 76.9558;

  static const List<String> volunteerScheduleOptions = [
    'Weekdays',
    'Weekends',
    'Evenings',
    'On Call / Flexible',
  ];

  static String normalizeSchedule(String? value) {
    if (value == null || value.trim().isEmpty) return 'Weekends';
    if (value == 'Flexible') return 'On Call / Flexible';
    return volunteerScheduleOptions.contains(value) ? value : 'Weekends';
  }

  static const String firebaseSetupInstructions = '''
Firebase is currently running in offline-first local mode because platform Firebase credentials are not configured yet.

To connect your live Firebase project:
1. Create a Firebase project in the Firebase Console and enable Email/Password Auth, Cloud Firestore, and Cloud Messaging.
2. Run `dart pub global activate flutterfire_cli` and `flutterfire configure` inside `Source-Code/` to generate `lib/firebase_options.dart`.
3. Place `google-services.json` in `Source-Code/android/app/` and `GoogleService-Info.plist` in `Source-Code/ios/Runner/`.
4. Apply the Google Services plugin in `android/app/build.gradle.kts` and rebuild the app.
''';

  static const List<LearningArticle> learningArticles = [
    LearningArticle(
      id: 'asset-stewardship',
      category: 'Asset Stewardship',
      title: 'How to Register & Tag Shared Community Assets',
      summary:
          'Standardize asset naming, location coordinates, and condition grades so residents and volunteers locate resources rapidly.',
      body:
          'Record the exact landmark or street address along with map coordinates so emergency and volunteer teams can find water tanks, solar kiosks, halls, and tool libraries immediately. Always upload a clear daylight photo and verify condition status monthly.',
      badge: 'Core Standard',
      iconKey: 'asset',
    ),
    LearningArticle(
      id: 'water-catchment',
      category: 'Water & Eco-Assets',
      title: 'Maintaining Community Rainwater & Storage Infrastructure',
      summary:
          'Clean roof catchment surfaces, inspect first-flush diverters, and verify tank capacity before seasonal rains.',
      body:
          'Organic debris lowers water quality and clogs downspouts during heavy downpours. Installing sloped mesh leaf guards (2–4 mm) and first-flush diverters (~20–25 L per 100 m²) keeps community tanks cleaner and extends pump lifespan.',
      badge: 'Eco Guide',
      iconKey: 'water',
    ),
    LearningArticle(
      id: 'volunteer-safety',
      category: 'Volunteer Operations',
      title: 'Safe Inspection & Maintenance Protocol for Volunteers',
      summary:
          'Checklist for inspecting shared tools, community gardens, and public facilities before updating availability status.',
      body:
          'Never mark an asset Available if structural latches, electrical seals, or water filtration valves show leaks or wear. Switch status to Maintenance, log a Community Need ticket, and attach notes so Admins can schedule repairs.',
      badge: 'Field Checklist',
      iconKey: 'volunteer',
    ),
    LearningArticle(
      id: 'offline-sync',
      category: 'Field Sync',
      title: 'Working Offline in Low-Connectivity Neighborhoods',
      summary:
          'Register assets and community requests without internet access—Assetra caches locally and queues sync safely.',
      body:
          'When field teams lose mobile coverage, Assetra persists edits locally in SharedPreferences and adds each mutation to the pending sync queue. Once network connectivity returns, tap Sync Now or allow automatic reconciliation.',
      badge: 'Offline First',
      iconKey: 'sync',
    ),
  ];
}

class LearningArticle {
  const LearningArticle({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.body,
    required this.badge,
    required this.iconKey,
  });

  final String id;
  final String category;
  final String title;
  final String summary;
  final String body;
  final String badge;
  final String iconKey;
}
