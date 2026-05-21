import 'package:flutter/foundation.dart';
import 'package:lumora/core/config/app_config.dart';
import 'package:lumora/services/analytics/analytics_platform.dart';
import 'package:lumora/services/analytics/posthog_http_transport.dart';
import 'package:lumora/services/analytics/posthog_web_bootstrap.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

enum _AnalyticsTransport { disabled, sdk, http }

/// PostHog-backed analytics. No-ops when API key is missing or placeholder.
class AnalyticsService {
  bool _initialized = false;
  _AnalyticsTransport _transport = _AnalyticsTransport.disabled;
  final PosthogHttpTransport _http = PosthogHttpTransport();
  String? _distinctId;
  static const _distinctIdKey = 'posthog_distinct_id';

  bool get isEnabled => _initialized;
  bool get usesHttpFallback => _transport == _AnalyticsTransport.http;

  Future<void> initialize() async {
    if (_initialized) return;

    if (!AppConfig.hasPosthog) {
      if (kDebugMode) {
        debugPrint(
          '[Analytics] PostHog disabled — set POSTHOG_API_KEY in .env',
        );
      }
      return;
    }

    final apiKey = AppConfig.posthogApiKey;
    final host = AppConfig.posthogHost;

    if (requiresWebPosthogJs) {
      await ensurePosthogWebInitialized(apiKey: apiKey, host: host);
      _transport = _AnalyticsTransport.sdk;
      final config = _sdkConfig(apiKey, host);
      await Posthog().setup(config);
    } else if (useHttpTransport) {
      _distinctId = await _loadOrCreateDistinctId();
      _transport = _AnalyticsTransport.http;
      if (kDebugMode) {
        debugPrint(
          '[Analytics] PostHog HTTP transport active (Windows/Linux desktop)',
        );
      }
    } else {
      _transport = _AnalyticsTransport.sdk;
      final config = _sdkConfig(apiKey, host);
      await Posthog().setup(config);
    }

    _initialized = true;

    if (kDebugMode) {
      debugPrint('[Analytics] PostHog ready ($_transport)');
    }

    await capture(
      'app_opened',
      properties: {
        'app_version': AppConfig.appVersion,
        'transport': _transport.name,
      },
    );
  }

  PostHogConfig _sdkConfig(String apiKey, String host) {
    final config = PostHogConfig(apiKey);
    config.host = host;
    config.debug = kDebugMode;
    config.flushAt = kDebugMode ? 1 : 20;
    config.captureApplicationLifecycleEvents = true;
    config.errorTrackingConfig.captureFlutterErrors = true;
    config.errorTrackingConfig.capturePlatformDispatcherErrors = true;
    config.errorTrackingConfig.captureIsolateErrors = true;
    config.errorTrackingConfig.captureNativeExceptions = true;
    return config;
  }

  Future<String> _loadOrCreateDistinctId() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_distinctIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final id = const Uuid().v4();
    await prefs.setString(_distinctIdKey, id);
    return id;
  }

  String get _activeDistinctId => _distinctId ?? '';

  Future<void> identify({
    required String userId,
    Map<String, Object>? properties,
  }) async {
    if (!_initialized) return;

    if (_transport == _AnalyticsTransport.http) {
      _distinctId = userId;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_distinctIdKey, userId);
      if (properties != null && properties.isNotEmpty) {
        await capture('\$set', properties: properties);
      }
      return;
    }

    await Posthog().identify(
      userId: userId,
      userProperties: properties,
    );
  }

  Future<void> reset() async {
    if (!_initialized) return;

    if (_transport == _AnalyticsTransport.http) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_distinctIdKey);
      _distinctId = await _loadOrCreateDistinctId();
      return;
    }

    await Posthog().reset();
  }

  Future<void> capture(
    String event, {
    Map<String, Object>? properties,
  }) async {
    if (!_initialized) return;

    if (_transport == _AnalyticsTransport.http) {
      try {
        await _http.capture(
          apiKey: AppConfig.posthogApiKey,
          distinctId: _activeDistinctId,
          event: event,
          properties: properties,
        );
        if (kDebugMode) debugPrint('[Analytics] → $event (http)');
      } catch (e, st) {
        if (kDebugMode) debugPrint('[Analytics] capture failed: $e\n$st');
      }
      return;
    }

    await Posthog().capture(
      eventName: event,
      properties: properties,
    );
    if (kDebugMode) debugPrint('[Analytics] → $event (sdk)');
  }

  Future<void> screen(
    String name, {
    Map<String, Object>? properties,
  }) async {
    if (!_initialized) return;

    if (_transport == _AnalyticsTransport.http) {
      try {
        await _http.screen(
          apiKey: AppConfig.posthogApiKey,
          distinctId: _activeDistinctId,
          screenName: name,
          properties: properties,
        );
        if (kDebugMode) debugPrint('[Analytics] screen → $name (http)');
      } catch (e, st) {
        if (kDebugMode) debugPrint('[Analytics] screen failed: $e\n$st');
      }
      return;
    }

    await Posthog().screen(
      screenName: name,
      properties: properties,
    );
  }
}
