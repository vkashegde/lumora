import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:lumora/core/config/app_config.dart';

/// Sends events to PostHog's HTTP capture API (Windows/Linux desktop fallback).
class PosthogHttpTransport {
  PosthogHttpTransport() : _dio = Dio();

  final Dio _dio;

  String get _captureUrl {
    final host = AppConfig.posthogHost.replaceAll(RegExp(r'/+$'), '');
    return '$host/capture/';
  }

  Future<void> capture({
    required String apiKey,
    required String distinctId,
    required String event,
    Map<String, Object>? properties,
  }) async {
    final props = <String, dynamic>{
      'distinct_id': distinctId,
      '\$lib': 'lumora-flutter',
      ...?properties?.map((k, v) => MapEntry(k, v)),
    };

    final response = await _dio.post<Map<String, dynamic>>(
      _captureUrl,
      data: {
        'api_key': apiKey,
        'event': event,
        'properties': props,
      },
      options: Options(
        headers: {'Content-Type': 'application/json'},
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    if (kDebugMode && (response.statusCode ?? 0) >= 400) {
      debugPrint(
        '[Analytics] PostHog HTTP ${response.statusCode}: ${response.data}',
      );
    }
  }

  Future<void> screen({
    required String apiKey,
    required String distinctId,
    required String screenName,
    Map<String, Object>? properties,
  }) async {
    await capture(
      apiKey: apiKey,
      distinctId: distinctId,
      event: '\$screen',
      properties: {
        '\$screen_name': screenName,
        ...?properties,
      },
    );
  }
}
