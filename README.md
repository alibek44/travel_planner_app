# ✈️ Travel Planner

A collaborative travel planning mobile app built with **Flutter 3.41**, **Firebase**, and **Drift (SQLite)**, following strict **Clean Architecture** with **Riverpod** state management.

Plan trips, build day-by-day itineraries, get live weather for your destination, and share trips with travel partners — with real-time Firestore sync and full offline support.

---

## Table of Contents

1. [Features](#features)
2. [Architecture](#architecture)
3. [Tech Stack](#tech-stack)
4. [Folder Structure](#folder-structure)
5. [Setup](#setup)
6. [Running the App](#running-the-app)
7. [Code Generation](#code-generation)
8. [Team & Contributions](#team--contributions)
9. [Branching Strategy](#branching-strategy)

---

## Features

| Feature | Details |
|---|---|
| **Authentication** | Email/password sign-up & sign-in via Firebase Auth; auth-gated routing |
| **Trips** | Create, view, share, and delete trips with cover images and date ranges |
| **Destination search** | Debounced live autocomplete via Nominatim (OpenStreetMap) — no API key needed |
| **Day-by-day itinerary** | Typed items (activity / accommodation / transport / meal / other) with location, duration, and cost |
| **Live weather** | Current conditions per destination via OpenWeatherMap |
| **Collaborative planning** | Shared trips sync itinerary changes in real time across devices via Firestore |
| **Offline-first** | Every read/write hits Drift (SQLite) first; Firestore syncs in the background |
| **Themes** | Light / Dark / System — selected via a segmented button, persisted via SharedPreferences |
| **Responsive layout** | 2-column grid on phones, 3-column on tablets and desktop |

---

## Architecture

The project follows **Clean Architecture** with strict layer boundaries — the presentation layer never imports from `data/`, and the domain layer has zero Flutter or Firebase dependencies.

```
┌──────────────────────────────────────────────────────────────────────┐
│                          PRESENTATION                                │
│          Screens · Widgets · Riverpod providers · GoRouter           │
│                              │                                       │
│                        (uses only domain)                            │
│                              ▼                                       │
├──────────────────────────────────────────────────────────────────────┤
│                             DOMAIN                                   │
│         Entities (freezed) · Repository interfaces · Use cases       │
│                              │                                       │
│                        (implemented by data)                         │
│                              ▼                                       │
├──────────────────────────────────────────────────────────────────────┤
│                              DATA                                    │
│    Models · Local source (Drift) · Remote source (Firebase/Chopper)  │
│                      · Repository implementations                    │
└──────────────────────────────────────────────────────────────────────┘
                               │
           ┌───────────────────┼────────────────────┐
           ▼                   ▼                    ▼
    Firebase Auth +       Drift / SQLite       Chopper REST
    Cloud Firestore        (offline)        (Nominatim, OpenWeather)
```

### Write path
```
UI → Notifier → UseCase → Repository → Drift (immediate) → Firestore (.ignore(), background)
```

### Read path
```
UI ← StreamProvider ← Repository.watch ← Drift.watch
                                    ↑
              Firestore listener mirrors remote changes into Drift
```

This keeps the UI always responsive and the app fully usable offline, while remote changes propagate the moment connectivity returns.

---

## Tech Stack

| Concern | Library | Version |
|---|---|---|
| Framework | Flutter / Dart | 3.41 / 3.11 |
| State management | flutter_riverpod + riverpod_generator | 2.6.x |
| Navigation | go_router | 14.x |
| Firebase | firebase_core, firebase_auth, cloud_firestore | latest |
| Local database | drift + drift_flutter + sqlite3_flutter_libs | 2.28.x |
| HTTP client | chopper + chopper_generator | 8.x |
| Code generation | freezed, json_serializable, build_runner | latest |
| Preferences | shared_preferences | 2.5.x |
| IDs | uuid | 4.5.x |
| Date formatting | intl | 0.20.x |

---

## Folder Structure

```
lib/
├── main.dart                    # Entry point — Firebase init + SharedPreferences bootstrap
├── app.dart                     # Root widget, MaterialApp.router, ThemeModeNotifier
│
├── core/
│   ├── constants/               # AppConstants (API keys, app name)
│   ├── database/                # Drift AppDatabase + Riverpod provider (separate files to avoid build_runner conflict)
│   ├── errors/                  # Sealed Failure hierarchy + typed Exceptions
│   ├── router/                  # GoRouter with _AuthStateListenable redirect
│   ├── services/                # SharedPreferencesService (theme, currency, locale)
│   ├── theme/                   # Material 3 light & dark ThemeData (seed colour #1A6B8A)
│   └── utils/                   # Either<L, R> sealed class with fold()
│
├── features/
│   ├── auth/
│   │   ├── domain/              # UserEntity · AuthRepository · Login/Register/LogoutUseCase
│   │   ├── data/                # FirebaseAuthDataSource (full error-code mapping) · AuthRepositoryImpl
│   │   └── presentation/        # AuthNotifier · LoginScreen · RegisterScreen · shared widgets
│   │
│   ├── trips/
│   │   ├── domain/              # TripEntity · TripsRepository · 4 use cases
│   │   ├── data/                # TripModel · Drift + Firestore sources · Chopper(Nominatim) · RepositoryImpl
│   │   └── presentation/        # TripsNotifier · TripsListScreen · TripDetailScreen · CreateTripScreen · TripCard
│   │
│   ├── planning/
│   │   ├── domain/              # PlanItemEntity · PlanningRepository · 4 use cases
│   │   ├── data/                # PlanItemModel · Drift + Firestore sources · Chopper(OpenWeatherMap) · RepositoryImpl
│   │   └── presentation/        # PlanningNotifier · PlanningScreen · ItineraryItemScreen · WeatherCard · ItineraryItemCard
│   │
│   └── settings/
│       ├── domain/              # SettingsEntity · SettingsRepository (interface)
│       └── presentation/        # SettingsScreen (theme toggle · currency · sign-out)
│
└── shared/
    └── widgets/                 # AppLoading · ErrorView · LoadingOverlay · EmptyState
```

---

## Setup

### 1 — Install dependencies

```bash
flutter --version   # must be ≥ 3.41
flutter pub get
```

### 2 — Configure Firebase

Create a project at <https://console.firebase.google.com>, enable **Email/Password** sign-in, and create a **Cloud Firestore** database. Then run:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This generates `lib/firebase_options.dart` which is already imported in `main.dart`.

### 3 — OpenWeatherMap API key *(optional — app works without it)*

Get a free key at <https://openweathermap.org/api> (60 calls/min free tier) and paste it:

```dart
// lib/core/constants/app_constants.dart
static const String openWeatherApiKey = 'YOUR_KEY_HERE';
```

The weather card hides itself gracefully when the key is the placeholder string — no crashes, no console spam.

> **Destination search** (Nominatim) requires **no key** — it's free and open.

### 4 — Run code generation

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Running the App

```bash
flutter run                      # default connected device
flutter run -d <device-id>       # specific device
flutter run -d chrome            # web
flutter run -d macos             # desktop
flutter devices                  # list available targets
```

---

## Code Generation

| Generator | Output | Used by |
|---|---|---|
| `freezed` | `*.freezed.dart` | All domain entities |
| `json_serializable` | `*.g.dart` | WeatherModel and sub-classes |
| `riverpod_generator` | `*.g.dart` | All providers |
| `drift_dev` | `app_database.g.dart` | Database schema & queries |
| `chopper_generator` | `*.chopper.dart` | REST service clients |

> **Drift vs Riverpod conflict** — both generators target `*.g.dart`. Solved by keeping the Drift `@DriftDatabase` class in `app_database.dart` (generates `app_database.g.dart`) and the `@Riverpod` provider in a separate `database_provider.dart` (generates `database_provider.g.dart`).

Re-run after any annotation or schema change:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Team & Contributions

| Developer | Role | Modules owned | Key contributions |
|---|---|---|---|
| **Alibek Assylbekuly** | Team Lead · Architecture & Auth | `core/` · `features/auth/` · `features/settings/` · `shared/widgets/` | Project scaffolding, Clean-Architecture layer boundaries, Material 3 theming, GoRouter with auth redirect, Firebase Auth integration, LoginScreen + RegisterScreen, SettingsScreen, reusable AppLoading / ErrorView widgets |
| **Ayim Pangerey** | Trips & Offline Sync | `features/trips/` · `core/database/` | Drift schema & migrations, offline-first TripsRepositoryImpl, Firestore background sync, Nominatim destination autocomplete (Chopper), TripsListScreen responsive grid, TripDetailScreen, CreateTripScreen, sample-data seeder |
| **Sabina Zhumagalieva** | Planning & Collaboration | `features/planning/` | PlanItemEntity & CRUD use cases, OpenWeatherMap Chopper integration, WeatherModel with json_serializable, real-time collaborative sync via Firestore `sharedTrips` collection, PlanningScreen with Slivers, ItineraryItemScreen form, ItineraryItemCard widget |

---

## Branching Strategy

This repository uses **GitHub Flow** adapted for a three-person team, with one long-lived integration branch (`dev`) per sprint.

```
main          ← protected · always releasable
 └── dev      ← integration branch · all features merge here first
      ├── feature/auth        (Alibek Assylbekuly)
      ├── feature/trips       (Ayim Pangerey)
      └── feature/planning    (Sabina Zhumagalieva)
```

**Workflow:**
1. Branch off `dev` → `feature/<name>`.
2. Open a pull request against `dev` — requires one approval and a clean `flutter analyze`.
3. Merge with `--no-ff` to preserve the branch history.
4. When `dev` is stable and all features land, `dev` → `main` (tagged release).

**Commit convention (Angular style):**

```
feat(auth): add FirebaseAuthDataSource with error-code mapping
fix(trips): correct date range validation logic
chore: run build_runner, regenerate *.g.dart files
docs: update README setup instructions
```
