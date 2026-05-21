import 'dart:io';

/// PostHog Flutter native SDK does not support Windows or Linux desktop.
bool get useHttpTransport => Platform.isWindows || Platform.isLinux;

bool get requiresWebPosthogJs => false;
