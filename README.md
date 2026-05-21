# Lumora

Premium cinematic cross-platform entertainment app built with Flutter.

## Platforms

- Android
- iOS
- Web

## Setup

1. Install [Flutter](https://docs.flutter.dev/get-started/install) (latest stable).

2. Copy environment file and add your API keys:

```bash
cp .env.example .env
```

| Variable | Description |
|----------|-------------|
| `TMDB_API_KEY` | [TMDb API](https://www.themoviedb.org/settings/api) key |
| `SUPABASE_URL` | Supabase project URL |
| `SUPABASE_ANON_KEY` | Supabase anon public key |
| `POSTHOG_API_KEY` | [PostHog](https://posthog.com) project API key (analytics disabled if omitted) |
| `POSTHOG_HOST` | PostHog ingest host (`https://us.i.posthog.com` or `https://eu.i.posthog.com`) |

3. Install dependencies and generate code:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

4. Run the app:

```bash
flutter run
```

## Supabase setup

Run in [Supabase SQL Editor](https://supabase.com/dashboard) (in order):

| Script | Purpose |
|--------|---------|
| [`supabase/profiles.sql`](supabase/profiles.sql) | User profiles, interests (for future recommendations), auto-create profile on signup |
| [`supabase/bookmarks.sql`](supabase/bookmarks.sql) | Saved movies & actors (cloud sync) |

**Profiles** store `username`, `display_name`, `bio`, `avatar_url`, `theme_mode` (`light` / `dark`), and a `preferences` JSON column for future settings.

If you already created `profiles` before `theme_mode` existed, also run [`supabase/migrations/add_theme_mode_to_profiles.sql`](supabase/migrations/add_theme_mode_to_profiles.sql).

**Profile interests** store weighted signals (`genre`, `actor`, `keyword`, etc.) for a future recommendation engine.

Without these tables, the app still works: bookmarks stay local, and the profile UI falls back to auth metadata.

## Analytics (PostHog)

With `POSTHOG_API_KEY` set, Lumora sends:

- **Automatic**: screen views (`PosthogObserver` + named routes), app lifecycle, Flutter/native errors
- **Auth**: sign in, sign up, sign out, password reset; user `identify` on login
- **Content**: movie/TV/actor detail views, bookmark add/remove
- **Search**: search performed, discover browse with filters
- **Settings**: theme changes, profile updates

Events are defined in `lib/services/analytics/analytics_events.dart`. The SDK is initialized from Dart (`.env`) with `AUTO_INIT` disabled on Android/iOS.

**Platform notes:**

| Platform | Transport |
|----------|-----------|
| Android / iOS / macOS | PostHog Flutter SDK |
| Web (Chrome) | `posthog-js` (stub in `web/index.html` + Dart `posthog.init`) |
| Windows / Linux desktop | HTTP capture API (SDK does not support desktop) |

If you develop on **Windows**, run `flutter run -d chrome` for web testing, or use the built-in HTTP fallback (check debug console for `[Analytics] → event (http)`).

## Architecture

Feature-first Clean Architecture:

```
lib/
├── app/           # App widget, shell, bloc observer
├── core/          # Config, DI, network, utils
├── features/      # auth, home, search, movie, actor, bookmarks, profile, discover, settings
├── routing/       # GoRouter
├── services/      # TMDb, Supabase, PostHog analytics, local storage
├── shared/        # Models, reusable UI
└── theme/         # Colors, typography, themes
```

## Deployment (Vercel)

See **[deployment.md](deployment.md)** for a step-by-step guide to deploy the Flutter web app to Vercel (env vars, Supabase auth URLs, SPA routing, troubleshooting).

## Tech stack

- **State:** flutter_bloc / Cubit
- **Routing:** go_router
- **API:** Dio + TMDb
- **Auth:** Supabase
- **Local:** Hive
- **UI:** responsive_framework, flutter_animate, cached_network_image, shimmer, palette_generator
