import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';

class FirebaseService {
  static bool _isInitialized = false;

  static bool get isInitialized => _isInitialized;
  static bool _initFailed = false;
  static bool get initFailed => _initFailed;

  static Future<void> initialize() async {
    if (_isInitialized) {
      debugPrint('[NEXORA] Firebase already initialized.');
      return;
    }
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _isInitialized = true;
      debugPrint('[NEXORA] Firebase Core initialized successfully.');
    } catch (e) {
      _initFailed = true;
      debugPrint('[NEXORA] Firebase Core initialization failed: $e');
    }
  }
}
