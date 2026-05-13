# Snippets

A Flutter mobile app for collecting, sharing, and rediscovering favourite passages from books. Browse a continuously updating feed of literary snippets, react with likes/dislikes, bookmark the ones worth re-reading, contribute your own, and track your reading taste over time — all backed by Supabase.

Built as the term project for the Mobile App Development (MAD) course.

---

## Table of contents

- [Features](#features)
- [Tech stack](#tech-stack)
- [Architecture](#architecture)
- [Project structure](#project-structure)
- [Getting started](#getting-started)
- [Supabase setup](#supabase-setup)
- [Running the app](#running-the-app)
- [Database schema](#database-schema)
- [Roadmap](#roadmap)
- [License](#license)

---

## Features

- **Email + Google authentication** via Supabase Auth (with OAuth deep-link callback configured for Android).
- **Snippets feed** — a paginated, chronological feed of paragraphs pulled from every book in the library.
- **Discover** — a shuffled view that surfaces less-seen passages and lets users explore by book.
- **Vault** — a personal collection of liked and bookmarked snippets, grouped and searchable.
- **Reactions** — like, dislike, or bookmark any snippet; toggling a like clears a dislike and vice versa.
- **Add your own** — contribute new snippets to existing books or create new book entries (title, author, optional description).
- **Stats** — see totals (likes, dislikes, bookmarks) and a per-book breakdown rendered with `fl_chart`.
- **Profile** — update password, upload an avatar to Supabase Storage, and view account info.
- **Polished UI** — Material 3, custom colour tokens, Google Fonts (Playfair Display + Inter + Merriweather), staggered list animations.

## Tech stack

| Layer        | Choice                                                                 |
| ------------ | ---------------------------------------------------------------------- |
| Framework    | [Flutter](https://flutter.dev) (Dart SDK ^3.10.7)                      |
| Backend      | [Supabase](https://supabase.com) — Postgres, Auth, Storage             |
| State        | `StatefulWidget` + Supabase auth stream (no extra state library)        |
| UI           | Material 3, `google_fonts`, `fl_chart`, `flutter_staggered_animations` |
| Media        | `image_picker` for avatar uploads, `url_launcher` for external links   |
| Lints        | `flutter_lints`                                                        |

Targets Android, iOS, web, macOS, Windows and Linux — though development and testing have focused on Android.

## Architecture

The app follows a thin three-layer split:

```
┌────────────────────────────┐
│         screens/           │  Stateful widgets, one per route. UI only.
└─────────────┬──────────────┘
              │ calls
┌─────────────▼──────────────┐
│         services/          │  AuthService, ParagraphService.
│                            │  Wrap the Supabase client; expose Futures.
└─────────────┬──────────────┘
              │ talks to
┌─────────────▼──────────────┐
│         Supabase           │  Postgres tables + Auth + Storage bucket.
└────────────────────────────┘
```

- **`lib/main.dart`** boots Supabase and renders an `AuthGate` that swaps between `WelcomeScreen` (signed out) and `MainShell` (signed in).
- **`MainShell`** owns the bottom navigation and routes between Feed → Discover → Vault → Stats → Profile.
- **Models** (`Book`, `Paragraph`) are immutable-ish data classes with `fromJson`/`toJson` for Supabase rows.
- **Services** are plain singletons-by-construction; they pull `Supabase.instance.client` rather than receiving it via DI.

## Project structure

```
book_app/
├── lib/
│   ├── main.dart                # App entry + auth gate
│   ├── config/
│   │   ├── app_theme.dart       # Colours, gradients, Material 3 theme
│   │   └── supabase_config.dart # Supabase project URL + anon key
│   ├── models/
│   │   ├── book.dart
│   │   └── paragraph.dart
│   ├── services/
│   │   ├── auth_service.dart    # Sign in/up, OAuth, avatar upload
│   │   └── paragraph_service.dart # CRUD for books, paragraphs, reactions
│   └── screens/
│       ├── welcome_screen.dart
│       ├── login_screen.dart
│       ├── signup_screen.dart
│       ├── main_shell.dart      # Bottom nav container
│       ├── home_screen.dart     # Feed
│       ├── discover_screen.dart
│       ├── vault_screen.dart    # Liked + bookmarked
│       ├── stats_screen.dart
│       ├── profile_screen.dart
│       ├── add_snippet_screen.dart
│       ├── settings_screen.dart
│       ├── about_screen.dart
│       └── help_support_screen.dart
├── test/widget_test.dart
├── android/  ios/  web/  macos/  linux/  windows/
├── pubspec.yaml
└── analysis_options.yaml
```

## Getting started

### Prerequisites

- Flutter SDK **3.x** (Dart **^3.10.7**). Run `flutter doctor` and resolve any reported issues.
- Android Studio or Xcode for device/simulator builds.
- A free [Supabase](https://supabase.com) project.

### Clone and install

```bash
git clone https://github.com/awaisnazir08/book_app.git
cd book_app
flutter pub get
```

## Supabase setup

1. **Create a project** at [supabase.com](https://supabase.com) and note the **Project URL** and **anon public key** (Project settings → API).
2. **Update credentials** in `lib/config/supabase_config.dart`:

   ```dart
   class SupabaseConfig {
     static const String supabaseUrl     = 'https://<your-project>.supabase.co';
     static const String supabaseAnonKey = '<your-anon-key>';
   }
   ```

   > The anon key is intended to be embedded in client apps; row-level security policies are what protect your data. Configure RLS on every table you create.

3. **Create the storage bucket** `Avatar` (public) for profile images.
4. **Configure Google OAuth** (optional) under Authentication → Providers, and add the redirect URI `io.supabase.bookapp://login-callback/`. The Android deep-link is already wired up in `android/app/src/main/AndroidManifest.xml`.

## Running the app

```bash
# Android emulator / device
flutter run

# iOS simulator
flutter run -d ios

# Web
flutter run -d chrome
```

To build a release APK:

```bash
flutter build apk --release
```

## Database schema

The app expects the following tables. Adjust column types/RLS to taste.

### `books`

| Column        | Type        | Notes                       |
| ------------- | ----------- | --------------------------- |
| `id`          | uuid PK     | `default gen_random_uuid()` |
| `title`       | text        | required                    |
| `author`      | text        | optional                    |
| `description` | text        | optional                    |
| `created_at`  | timestamptz | `default now()`             |

### `paragraphs`

| Column             | Type        | Notes                          |
| ------------------ | ----------- | ------------------------------ |
| `id`               | uuid PK     |                                |
| `book_id`          | uuid FK     | → `books.id`                   |
| `content`          | text        | the paragraph itself           |
| `paragraph_number` | int         | auto-incremented per book      |
| `created_at`       | timestamptz | `default now()`                |

### `user_likes`, `user_dislikes`, `user_bookmarks`

All three share the same shape:

| Column         | Type        |
| -------------- | ----------- |
| `id`           | uuid PK     |
| `user_id`      | uuid        | → `auth.users.id`              |
| `paragraph_id` | uuid        | → `paragraphs.id`              |
| `created_at`   | timestamptz |

Add a unique constraint on `(user_id, paragraph_id)` for each.

### Storage

- Bucket **`Avatar`** (public), used for `profile_images/profile_<userId>.jpg`.

## Roadmap

Ideas worth exploring next:

- Full-text search across paragraphs
- Following users / curated lists
- Highlight + quote-card sharing to social media
- Offline cache via `drift` or `sqflite`
- Dark theme variant (palette is already structured for it)
- Migrate state to `riverpod` or `bloc` once screens grow

## License

Released for educational use as part of the MAD course. Choose and add a license (e.g. MIT) if you intend to distribute publicly.
