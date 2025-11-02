import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class CrashlyticsService {
  static final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

  static void initialize() {
    FlutterError.onError = (errorDetails) {
      _crashlytics.recordFlutterFatalError(errorDetails);
    };

    // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
    PlatformDispatcher.instance.onError = (error, stack) {
      _crashlytics.recordError(error, stack, fatal: true);
      return true;
    };

    if (kDebugMode) {
      print('Crashlytics initialized');
    }
  }

  static Future<void> recordError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    try {
      await _crashlytics.recordError(
        exception,
        stackTrace,
        reason: reason,
        fatal: fatal,
      );
      if (kDebugMode) {
        print('Error recorded to Crashlytics: $exception');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error recording to Crashlytics: $e');
      }
    }
  }

  static Future<void> log(String message) async {
    try {
      await _crashlytics.log(message);
      if (kDebugMode) {
        print('Crashlytics log: $message');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error logging to Crashlytics: $e');
      }
    }
  }

  static Future<void> setUserIdentifier(String identifier) async {
    try {
      await _crashlytics.setUserIdentifier(identifier);
    } catch (e) {
      if (kDebugMode) {
        print('Error setting user identifier: $e');
      }
    }
  }

  static void testCrash() {
    if (kDebugMode) {
      print('Triggering test crash...');
    }
    _crashlytics.crash();
  }

  static void testError() {
    try {
      throw Exception('Test exception for Crashlytics');
    } catch (e, stackTrace) {
      recordError(e, stackTrace, reason: 'Test error', fatal: false);
    }
  }
}
