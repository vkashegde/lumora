/// PostHog event names — use `[object] [verb]` format per PostHog docs.
abstract final class AnalyticsEvents {
  // Auth
  static const userSignedIn = 'user_signed_in';
  static const userSignedUp = 'user_signed_up';
  static const userSignedOut = 'user_signed_out';
  static const passwordResetRequested = 'password_reset_requested';

  // Content
  static const contentViewed = 'content_viewed';
  static const bookmarkAdded = 'bookmark_added';
  static const bookmarkRemoved = 'bookmark_removed';

  // Search & discovery
  static const searchPerformed = 'search_performed';
  static const discoverBrowsed = 'discover_browsed';

  // Settings & profile
  static const themeChanged = 'theme_changed';
  static const profileUpdated = 'profile_updated';
}
