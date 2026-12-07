import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../network/api_client.dart';

/// Manages Firebase Cloud Messaging push registration behind ENABLE_FIREBASE flag.
/// When Firebase is unconfigured in local dev or CI, calls safely no-op.
class PushNotificationService {
  final ApiClient _api;
  bool _initialized = false;
  String? _currentToken;

  PushNotificationService(this._api);

  Future<void> initializeIfEnabled() async {
    if (!AppConfig.enableFirebase || _initialized) return;
    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      _currentToken = await messaging.getToken();
      _initialized = true;
      messaging.onTokenRefresh.listen((newToken) {
        _currentToken = newToken;
        syncTokenWithBackend();
      });
    } catch (e) {
      debugPrint('[Push] Firebase initialization skipped: $e');
    }
  }

  Future<void> syncTokenWithBackend() async {
    if (!AppConfig.enableFirebase) return;
    await initializeIfEnabled();
    final token = _currentToken;
    if (token == null || token.isEmpty) return;
    final platform =
        kIsWeb
            ? 'web'
            : defaultTargetPlatform == TargetPlatform.iOS
            ? 'ios'
            : 'android';
    try {
      await _api.post<void>(
        '/notifications/device-tokens',
        data: {'token': token, 'platform': platform},
      );
    } catch (e) {
      debugPrint('[Push] Token sync failed: $e');
    }
  }

  Future<void> unregisterCurrentToken() async {
    final token = _currentToken;
    if (token == null || token.isEmpty) return;
    try {
      await _api.delete<void>('/notifications/device-tokens/$token');
    } catch (_) {
      // Ignore logout cleanup failure
    }
  }
}

final pushNotificationServiceProvider = Provider<PushNotificationService>(
  (ref) => PushNotificationService(ref.watch(apiClientProvider)),
);
