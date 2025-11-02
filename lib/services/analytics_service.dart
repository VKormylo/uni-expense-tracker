import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  static final FirebaseAnalyticsObserver _observer = FirebaseAnalyticsObserver(
    analytics: _analytics,
  );

  static FirebaseAnalyticsObserver get observer => _observer;

  static Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    try {
      await _analytics.logEvent(name: name, parameters: parameters);
      if (kDebugMode) {
        print('Analytics event logged: $name');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error logging analytics event: $e');
      }
    }
  }

  static Future<void> logLogin({String? loginMethod}) async {
    await logEvent(
      name: 'login',
      parameters: loginMethod != null ? {'method': loginMethod} : null,
    );
  }

  static Future<void> logRegistration({String? signUpMethod}) async {
    await logEvent(
      name: 'sign_up',
      parameters: signUpMethod != null ? {'method': signUpMethod} : null,
    );
  }

  static Future<void> logScreenView({required String screenName}) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  static Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    try {
      await _analytics.setUserProperty(name: name, value: value);
    } catch (e) {
      if (kDebugMode) {
        print('Error setting user property: $e');
      }
    }
  }
}
