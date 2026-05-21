import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

enum DeviceLayout { mobile, tablet, desktop }

extension ResponsiveContext on BuildContext {
  DeviceLayout get deviceLayout {
    if (ResponsiveBreakpoints.of(this).largerThan(TABLET)) {
      return DeviceLayout.desktop;
    }
    if (ResponsiveBreakpoints.of(this).largerThan(MOBILE)) {
      return DeviceLayout.tablet;
    }
    return DeviceLayout.mobile;
  }

  bool get isMobile => deviceLayout == DeviceLayout.mobile;
  bool get isTablet => deviceLayout == DeviceLayout.tablet;
  bool get isDesktop => deviceLayout == DeviceLayout.desktop;

  double get contentMaxWidth {
    return switch (deviceLayout) {
      DeviceLayout.mobile => double.infinity,
      DeviceLayout.tablet => 900,
      DeviceLayout.desktop => 1400,
    };
  }
}
