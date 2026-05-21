import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';

@JS('posthog.init')
external void _posthogInit(JSString apiKey, JSObject options);

@JS('posthog')
external JSObject? get _posthog;

/// Calls `posthog.init` on the stub loaded from [web/index.html].
Future<void> ensurePosthogWebInitialized({
  required String apiKey,
  required String host,
}) async {
  final deadline = DateTime.now().add(const Duration(seconds: 8));
  while (DateTime.now().isBefore(deadline)) {
    if (_posthog != null) {
      final options = {
        'api_host': host,
        'person_profiles': 'identified_only',
      }.jsify() as JSObject;
      _posthogInit(apiKey.toJS, options);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }

  if (kDebugMode) {
    debugPrint(
      '[Analytics] window.posthog not found — add PostHog loader to web/index.html',
    );
  }
}
