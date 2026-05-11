# Travel Planner

A full-stack collaborative travel planning app built with **Flutter**, **Firebase**, and **Drift** following **Clean Architecture** and **Riverpod** state management.

Plan trips, build day-by-day itineraries, get live weather forecasts for your destination, and share trips with travel partners — with real-time sync and full offline support.

---

## Table of Contents

1. [Features](#features)
2. [Architecture](#architecture)
3. [Tech Stack](#tech-stack)
4. [Folder Structure](#folder-structure)
5. [Setup](#setup)
6. [Running](#running)
7. [Code Generation](#code-generation)
8. [Team & Contributions](#team--contributions)
9. [Branching Model](#branching-model)

---

## Features

- **Authentication** — email/password sign-up & sign-in with Firebase Auth, with auth-gated routing.
- **Trips** — create, view, share, and delete trips, with cover images and date ranges.
- **Live destination search** — debounced autocomplete via the Nominatim (OpenStreetMap) geocoding API.
- **Day-by-day itinerary** — typed items (activity / accommodation / transport / meal / other) with location, duration, and cost.
- **Live weather** — current conditions per destination via OpenWeatherMap.
- **Collaborative planning** — shared trips stream itinerary changes in real time across devices via Firestore.
- **Offline-first** — every read & write hits a local Drift (SQLite) database first; Firestore syncs in the background.
- **Light / dark / system theme** — persisted via SharedPreferences.
- **Responsive layout** — 2-column grid on phones, 3-column on tablets and desktop.

---

## Architecture

The project follows **Clean Architecture** with strict layer boundaries: the presentation layer never imports from `data/`, and the domain layer has no Flutter or Firebase dependencies.

```
┌──────────────────────────────────────────────────────────────────────┐
│                          PRESENTATION                                │
│   Screens · Widgets · Riverpod providers · GoRouter                  │
│                              │                                       │
│                              ▼ (uses)                                │
├──────────────────────────────────────────────────────────────────────┤
│                            DOMAIN                                    │
│   Entities (freezed) · Repository interfaces · Use cases             │
│                              │                                       │
│                              ▼ (implements)                          │
├──────────────────────────────────────────────────────────────────────┤
│                             DATA                                     │
│   Models · Local data source (Drift) · Remote data source            │
│   (Firebase / Chopper) · Repository implementations                  │
└──────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
        ┌──────────────┬──────────────┬───────────────────┐
        │  Firebase    │   Drift /    │    Chopper        │
        │  Auth +      │   SQLite     │  (Nominatim,      │
        │  Firestore   │  (offline)   │   OpenWeatherMap) │
        └──────────────┴──────────────┴───────────────────┘
```

### Data flow — write
`UI → Notifier → UseCase → Repository → Local (Drift) → Remote (Firestore) [background, .ignore()]`

### Data flow — read
`UI ← StreamProvider ← Repository.watch ← Drift.watch  (Firestore listener mirrors into Drift)`

This keeps the UI responsive and the app fully usable offline, while remote changes propagate the moment a connection returns.

---

## Tech Stack

| Layer            | Technology |
|------------------|------------|
| Framework        | Flutter 3.41 · Dart 3.11 |
| State management | flutter_riverpod 2.6 · riverpod_generator |
| Routing          | go_router 14 |
| Auth & Sync      | firebase_core · firebase_auth · cloud_firestore |
| Local DB         | drift 2.28 · drift_flutter · sqlite3_flutter_libs |
| REST API         | chopper 8 (Nominatim, OpenWeatherMap) |
| Serialization    | freezed 3 · json_serializable |
| Persistence      | shared_preferences |
| IDs              | uuid |
| Codegen          | build_runner |

---

## Folder Structure

```
lib/
├── main.dart                         # App entry, Firebase + SharedPreferences bootstrap
├── app.dart                          # Root widget, MaterialApp.router, ThemeModeNotifier
│
├── core/
│   ├── constants/                    # App-wide constants (API keys, app name)
│   ├── database/                     # Drift database + Riverpod provider
│   ├── errors/                       # Sealed Failure / Exception hierarchies
│   ├── router/                       # GoRouter with auth redirect
│   ├── services/                     # SharedPreferences service
│   ├── theme/                        # Material 3 light/dark ThemeData
│   └── utils/                        # Either<L, R> sealed class
│
├── features/
│   ├── auth/
│   │   ├── domain/                   # UserEntity · AuthRepository · LoginUC / RegisterUC / LogoutUC
│   │   ├── data/                     # FirebaseAuthDataSource · AuthRepositoryImpl
│   │   └── presentation/             # auth_providers · LoginScreen · RegisterScreen
│   │
│   ├── trips/
│   │   ├── domain/                   # TripEntity · TripsRepository · 4 use cases
│   │   ├── data/                     # Drift + Firestore + Chopper(Nominatim) data sources
│   │   └── presentation/             # trips_providers · TripsListScreen · TripDetailScreen · CreateTripScreen
│   │
│   ├── planning/
│   │   ├── domain/                   # PlanItemEntity · PlanningRepository · 4 use cases
│   │   ├── data/                     # Drift + Firestore + Chopper(OpenWeatherMap) data sources
│   │   └── presentation/             # planning_providers · PlanningScreen · ItineraryItemScreen
│   │
│   └── settings/
│       ├── domain/                   # SettingsEntity · SettingsRepository (scaffolding)
│       └── presentation/             # SettingsScreen (theme · currency · sign-out)
│
└── shared/
    └── widgets/                      # AppLoading · ErrorView · LoadingOverlay · EmptyState
```

---

## Setup

### 1. Install Flutter & dependencies

```bash
flutter --version    # requires 3.41+
flutter pub get
```

### 2. Configure Firebase

Add a Firebase project at <https://console.firebase.google.com>, then run:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Enable **Email/Password** under **Authentication → Sign-in method** and create a **Cloud Firestore** database in production mode.

### 3. Add your OpenWeatherMap key

Get a free key at <https://openweathermap.org/api> and paste it into:

```dart
// lib/core/constants/app_constants.dart
static const String openWeatherApiKey = 'YOUR_OPENWEATHER_API_KEY';
```

No key is required for destination search (Nominatim is keyless).

### 4. Generate code

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Running

```bash
flutter run -d <device-id>   # phone / emulator
flutter run -d chrome        # web
flutter run -d macos         # desktop
```

---

## Code Generation

This project uses several generators that share `build_runner`:

| Generator           | Output suffix         | Used by |
|---------------------|-----------------------|---------|
| freezed             | `*.freezed.dart`      | Entities |
| json_serializable   | `*.g.dart`            | Weather model, etc. |
| riverpod_generator  | `*.g.dart`            | All providers |
| drift_dev           | `app_database.g.dart` | Database schema |
| chopper_generator   | `*.chopper.dart`      | REST clients |

> Drift and Riverpod generators both emit `*.g.dart` files — to avoid conflicts, the Drift database is kept in its own file (`app_database.dart`) and the Riverpod provider that exposes it lives in `database_provider.dart`.

Re-run after schema or annotation changes:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Team & Contributions

| Developer        | Role                          | Owned modules                                                                 | Key contributions |
|------------------|-------------------------------|-------------------------------------------------------------------------------|-------------------|
| **Developer A**  | Lead · Architecture & Auth    | `core/`, `features/auth/`, `features/settings/`, `shared/widgets/`            | Clean-architecture scaffolding, theming, GoRouter with auth redirect, Firebase Auth integration, Settings screen, reusable widgets |
| **Developer B**  | Trips & Offline Sync          | `features/trips/`, `core/database/`                                           | Drift schema & migrations, offline-first repository, Firestore sync, Nominatim destination search, Trips list / detail / create screens |
| **Developer C**  | Planning & Collaboration      | `features/planning/`                                                          | Itinerary CRUD, OpenWeatherMap integration, real-time Firestore collaboration (`sharedTrips`), Planning screen with Slivers, item editor |

---

## Branching Model

This repository uses a simplified **GitHub Flow** with one long-lived integration branch and one short-lived branch per feature.

```
main                  ← protected · always shippable
 └─ dev               ← integration branch · merge target for features
     ├─ feature/auth        (Developer A)
     ├─ feature/trips       (Developer B)
     └─ feature/planning    (Developer C)
```

Workflow:

1. Branch off `dev` into a `feature/*` branch.
2. Open a pull request against `dev`; require code review and a green analyzer (`flutter analyze`) before merge.
3. When `dev` is stable, fast-forward `main` and tag a release.
