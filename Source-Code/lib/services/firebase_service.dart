import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Safe Firebase initializer that detects whether native/Dart Firebase options
/// exist and falls back cleanly to offline-first local storage without crashing.
class FirebaseService {
  FirebaseService();

  bool _initialized = false;
  bool _isConfigured = false;
  String _statusMessage = 'Offline-first local storage mode active';

  bool get initialized => _initialized;
  bool get isConfigured => _isConfigured;
  String get statusMessage => _statusMessage;

  FirebaseAuth? get auth => _isConfigured ? FirebaseAuth.instance : null;
  FirebaseFirestore? get firestore => _isConfigured ? FirebaseFirestore.instance : null;
  FirebaseMessaging? get messaging => _isConfigured ? FirebaseMessaging.instance : null;

  Future<void> initializeSafely() async {
    if (_initialized) return;
    _initialized = true;
    try {
      if (Firebase.apps.isNotEmpty) {
        _isConfigured = true;
        _statusMessage = 'Connected to Firebase';
        return;
      }
      await Firebase.initializeApp();
      _isConfigured = true;
      _statusMessage = 'Connected to Firebase';
    } catch (_) {
      // Expected when google-services.json / GoogleService-Info.plist /
      // firebase_options.dart have not been generated yet.
      _isConfigured = false;
      _statusMessage =
          'Firebase config not found — running offline-first local repository';
    }
  }

  /// Requests FCM permissions & subscribes to community topics when configured.
  Future<String?> initializeMessaging() async {
    final fcm = messaging;
    if (fcm == null) return null;
    try {
      await fcm.requestPermission();
      await fcm.subscribeToTopic('community_updates');
      return await fcm.getToken();
    } catch (_) {
      return null;
    }
  }
}
