import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';

/// Feature-flagged analytics & crash reporting hook.
/// Ready to wire Firebase Analytics or Sentry without impacting local dev/CI builds.
class AnalyticsService {
  final bool enabled;

  const AnalyticsService({required this.enabled});

  void logEvent(String name, {Map<String, Object?> params = const {}}) {
    if (!enabled) return;
    if (kDebugMode) {
      debugPrint('[Analytics] $name $params');
    }
  }

  void recordError(Object error, StackTrace stack, {String? reason}) {
    if (!enabled && AppConfig.sentryDsn.isEmpty) return;
    if (kDebugMode) {
      debugPrint('[CrashReport] $reason: $error');
    }
  }
}

final analyticsServiceProvider = Provider<AnalyticsService>(
  (ref) => const AnalyticsService(enabled: AppConfig.enableAnalytics),
);
