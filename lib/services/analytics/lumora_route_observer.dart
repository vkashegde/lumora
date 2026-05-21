import 'package:flutter/widgets.dart';
import 'package:lumora/core/di/injection.dart';
import 'package:lumora/services/analytics/analytics_service.dart';

/// Records screen views via [AnalyticsService] (SDK or HTTP fallback).
class LumoraRouteObserver extends RouteObserver<ModalRoute<dynamic>>
    with WidgetsBindingObserver {
  LumoraRouteObserver() {
    WidgetsBinding.instance.addObserver(this);
    _appLifecycleState = WidgetsBinding.instance.lifecycleState;
  }

  AppLifecycleState? _appLifecycleState;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appLifecycleState = state;
  }

  bool get _isAppInForeground {
    final state = _appLifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  void _sendScreenView(Route<dynamic>? route) {
    if (route == null || !_isAppInForeground) return;
    if (route is! PageRoute) return;

    var screenName = route.settings.name;
    if (screenName == null || screenName.trim().isEmpty) return;
    if (screenName == '/') screenName = 'root (\'/\')';

    getIt<AnalyticsService>().screen(screenName);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _sendScreenView(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _sendScreenView(newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _sendScreenView(previousRoute);
  }
}
