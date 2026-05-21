# Travel Planner — Project Report

**Course:** Mobile Application Development  
**Institution:** [University Name]  
**Group:** [Group Number]  
**Submission Date:** May 21, 2026

| # | Name | Role |
|---|---|---|
| 1 | Alibek Assylbekuly | Team Lead · Architecture & Authentication |
| 2 | Ayim Pangerey | Trips Module & Offline Sync |
| 3 | Sabina Zhumagalieva | Planning Module & Collaboration |

---

## Abstract

This report documents the design, development, and deployment of **Travel Planner**, a cross-platform mobile application built with Flutter 3.41. The app allows users to create and manage trips, build day-by-day itineraries, view live weather conditions at their destinations, and collaborate on shared trips in real time. The project was developed over eleven days (May 11–21, 2026) by a team of three developers following Clean Architecture principles, Riverpod state management, and an offline-first data strategy using Drift (SQLite) with Firebase Cloud Firestore as the remote backend. The result is a fully functional app with zero static analysis issues, complete navigation flow, and real-time collaborative sync across devices.

---

## 1. Introduction

Planning a trip involves coordinating many details — destinations, accommodation, transport, activities, budgets, and shared decisions among travel companions. Existing planning tools are either too generic (notes apps) or too heavyweight (dedicated travel platforms with paywalls). The goal of this project was to build a focused, developer-quality travel planner that demonstrates modern mobile engineering practices within a university context.

### 1.1 Objectives

- Implement a **production-grade Flutter app** following Clean Architecture with strict layer isolation.
- Support **offline-first** operation so the app works without internet, syncing changes automatically when connectivity is restored.
- Enable **real-time collaborative planning** so multiple users can edit a shared trip simultaneously.
- Integrate **live weather data** via OpenWeatherMap and **destination autocomplete** via Nominatim (OpenStreetMap) — no paid API keys required for core functionality.
- Demonstrate **professional team workflow**: separate Git branches per developer, Angular-style commit messages, pull-request merges to an integration branch.

### 1.2 Scope

The application covers four functional areas: user authentication, trip management, itinerary planning, and app settings. It targets iOS and Android, with layouts that adapt to tablet and desktop screen widths.

---

## 2. Team Roles and Responsibilities

The project was divided into three independent feature branches, each owned by one developer. All feature branches merged into a shared `dev` integration branch before final release to `main`.

### Alibek Assylbekuly — Team Lead, Architecture & Authentication
Alibek was responsible for the overall project structure, cross-cutting concerns, and the authentication feature. He established the Clean Architecture folder layout and layer boundaries from day one, ensuring that neither Ayim nor Sabina would need to import Firebase or Drift directly into the domain layer. Specific deliverables include:

- Project scaffolding and `pubspec.yaml` dependency configuration
- `core/utils/either.dart` — custom sealed `Either<L, R>` class with `fold()` used as the universal result type across all repository methods
- `core/errors/` — sealed `Failure` hierarchy and typed `Exception` classes
- `core/router/app_router.dart` — GoRouter configuration with an `_AuthStateListenable` that automatically redirects unauthenticated users to the login screen
- `core/theme/app_theme.dart` — Material 3 light and dark `ThemeData` objects seeded from colour `#1A6B8A`
- `core/services/shared_preferences_service.dart` — persistence of theme mode, currency, and locale preferences
- Full `auth` feature: `FirebaseAuthDataSource` with exhaustive Firebase error-code mapping, `UserEntity` (freezed sealed class), `AuthRepository` interface + `AuthRepositoryImpl`, `LoginScreen`, `RegisterScreen`, reusable `AuthFormField` and `AuthHeader` widgets
- `settings` feature: `SettingsScreen` with a segmented theme toggle, currency dropdown, and sign-out confirmation dialog
- Integration bug fixes (Firebase options wiring, GoRouter route additions) during the final sprint

### Ayim Pangerey — Trips Module & Offline Sync
Ayim built everything related to creating, viewing, and persisting trips, including the local SQLite database that underpins the offline-first strategy. Deliverables include:

- `core/database/app_database.dart` — Drift `AppDatabase` with tables for Trips, ItineraryItems, and SavedPlaces; schema version 2 with migration
- `core/database/database_provider.dart` — separate Riverpod provider for the database (required to avoid a `build_runner` conflict between `drift_dev` and `riverpod_generator`, both targeting `*.g.dart`)
- `TripEntity` (freezed), `TripModel` with Drift table mapping, `TripsRepository` interface, and four use cases: `CreateTripUseCase`, `GetTripsUseCase`, `UpdateTripUseCase`, `DeleteTripUseCase`, `ShareTripUseCase`
- `TripsRepositoryImpl` — offline-first: every write hits Drift immediately and returns; Firestore sync runs as a fire-and-forget background operation (`.ignore()`)
- `DestinationApiService` (Chopper 8) — Nominatim OpenStreetMap autocomplete with debounce; zero API key required
- Riverpod providers: `tripsStreamProvider` (family, userId), `tripsNotifierProvider`, `destinationSearchProvider`
- `TripsListScreen` — responsive 2/3-column `GridView`, pull-to-refresh, auto-seed of two sample trips on first launch, one-time cover-image back-fill pass for existing trips
- `TripDetailScreen` with `SliverAppBar` hero cover image, `TripCard` widget with smooth `loadingBuilder` fade-in

### Sabina Zhumagalieva — Planning Module & Real-Time Collaboration
Sabina built the itinerary planning system, including the Firestore real-time listener that propagates changes from one collaborator's device to all others. Deliverables include:

- `PlanItemEntity` (freezed) with typed `PlanItemType` enum (activity / accommodation / transport / meal / other)
- `PlanningRepository` interface and four use cases: Create, Get (stream), Update, Delete plan items
- `PlanItemLocalDataSource` (Drift) and `PlanItemRemoteDataSource` (Firestore)
- `PlanningRepositoryImpl` — same offline-first pattern; a `sharedWith` list on each trip document enables selective Firestore listeners so only collaborators receive real-time updates
- `WeatherApiService` (Chopper 8) — OpenWeatherMap current-conditions endpoint; `WeatherModel` and `WeatherResponse` with `json_serializable`
- `WeatherCard` widget — hidden entirely when the API key is the placeholder string or when the network call fails; no crash, no console spam
- `PlanningScreen` — `CustomScrollView` with `SliverAppBar`, `SliverList` of `ItineraryItemCard` widgets grouped by day
- `ItineraryItemScreen` — full create/edit form with type selector, location, cost, and duration fields

---

## 3. System Architecture

The application follows **Clean Architecture** with three explicit layers. The rule is enforced by convention: files in `presentation/` never import from `data/`, and files in `domain/` import nothing from Flutter or Firebase.

```
┌──────────────────────────────────────────────────────┐
│                    PRESENTATION                       │
│   Screens · Widgets · Riverpod providers · GoRouter   │
│               (depends only on domain)                │
├──────────────────────────────────────────────────────┤
│                      DOMAIN                           │
│  Entities (freezed) · Repository interfaces · UseCases│
│            (pure Dart — zero Flutter deps)            │
├──────────────────────────────────────────────────────┤
│                       DATA                            │
│  Models · Local (Drift) · Remote (Firebase, Chopper)  │
│               · Repository implementations            │
└──────────────────────────────────────────────────────┘
           │                │               │
    Firebase Auth    Drift / SQLite    Chopper REST
    + Firestore        (offline)    (Nominatim, OWM)
```

### 3.1 Data Flow

**Write path:**  
`UI → Notifier → UseCase → Repository → Drift (returns immediately) → Firestore (background, .ignore())`

**Read path:**  
`UI ← StreamProvider ← Repository.watch ← Drift.watch`  
`Firestore listener → upsert into Drift → Drift stream emits → UI rebuilds`

This architecture keeps every user interaction instant (no loading spinner on writes), makes the app fully usable offline, and automatically replays Firestore changes into the local database the moment connectivity resumes.

### 3.2 State Management

All state is managed with **Riverpod 2.6** using the `riverpod_generator` annotation-driven API. Key providers:

| Provider | Type | Purpose |
|---|---|---|
| `tripsStreamProvider(userId)` | `StreamProvider.family` | Real-time stream of the user's trips from Drift |
| `tripsNotifierProvider` | `AsyncNotifier` | Exposes create / update / delete operations |
| `planItemsStreamProvider(tripId)` | `StreamProvider.family` | Real-time stream of itinerary items |
| `weatherForCityProvider(city)` | `FutureProvider.family` | Fetches live weather; returns null if API key missing |
| `destinationSearchProvider(query)` | `FutureProvider.family` | Nominatim autocomplete results |
| `authStateProvider` | `StreamProvider` | Firebase auth state changes; drives GoRouter redirect |
| `themeModeProvider` | `StateNotifier` | Light / Dark / System preference, persisted |

### 3.3 Navigation

GoRouter with nested sub-routes handles all navigation. An `_AuthStateListenable` wraps the `authStateProvider` stream and triggers a redirect to `/login` whenever the user is signed out — no manual route guarding needed in any screen.

---

## 4. Development Process

The project ran for eleven days across four Git branches following **GitHub Flow adapted for a three-person team**.

```
main        ← protected · always releasable
 └── dev    ← integration branch
      ├── feature/auth      (Alibek)
      ├── feature/trips     (Ayim)
      └── feature/planning  (Sabina)
```

### Day 1 — May 11: Project Kickoff (Alibek)

The project began with Alibek creating the Flutter project and immediately establishing the full folder skeleton (`core/`, `features/auth/`, `features/trips/`, `features/planning/`, `features/settings/`, `shared/`). This prevented any merge conflicts by giving each developer a pre-defined namespace.

On the same day he implemented the two foundational core utilities that every other layer would depend on:

1. **`Either<L, R>`** — a sealed class with `Left(L value)` and `Right(R value)` subclasses and a `fold(onLeft, onRight)` method. Every repository method returns `Future<Either<Failure, T>>`, so the presentation layer handles errors through the type system rather than try-catch.

2. **`Failure` hierarchy** — a sealed class with subtypes `NetworkFailure`, `CacheFailure`, `AuthFailure`, and `UnknownFailure`. Each carries a `message` and an optional `code`. This lets the UI display meaningful errors without knowing anything about Firebase error codes or Drift exceptions.

GoRouter and the Material 3 theme were also completed on day one, giving all three developers a runnable shell app to branch from.

### Days 2–3 — May 12–13: Authentication Feature (Alibek)

Alibek implemented the full authentication flow. `FirebaseAuthDataSource` wraps every Firebase Auth call in a try-catch that maps Firebase error codes (e.g. `wrong-password`, `user-not-found`, `email-already-in-use`) to typed `AuthException` instances, which are then converted to `AuthFailure` objects by the repository. This means the login screen receives a user-readable message string rather than a raw Firebase exception.

`UserEntity` is a freezed sealed class with `id`, `email`, and `displayName` fields. The `AuthRepository` interface defines three methods: `login`, `register`, and `logout`, each returning `Future<Either<Failure, UserEntity>>` or `Future<Either<Failure, void>>`. This interface lives in the domain layer, while the Firebase implementation lives in data — the presentation layer only ever imports the interface.

`LoginScreen` and `RegisterScreen` use a shared `AuthFormField` widget with built-in validation and a loading overlay that prevents double-submission. On May 13, the `feature/auth` branch was merged into `dev`.

### Days 3–6 — May 13–16: Trips Feature (Ayim)

Ayim's work began the same day auth merged to dev, branching off `dev` so she had access to the established router and providers.

**May 13 — Database schema.** The Drift `AppDatabase` defines three tables. The `Trips` table stores all trip metadata including a `sharedWith` column (comma-separated user IDs). `ItineraryItems` stores plan items with a foreign key to `Trips`. `SavedPlaces` caches Nominatim search results. An important technical decision was keeping `@DriftDatabase` in `app_database.dart` and the `@Riverpod` database provider in a separate `database_provider.dart` — both generators output `*.g.dart` files and running them in the same file caused a `build_runner` conflict that took about an hour to diagnose and resolve.

**May 14 — Domain and repository.** `TripEntity` uses freezed to generate an immutable class with `copyWith`, equality, and `toString`. `TripsRepositoryImpl` implements the offline-first write pattern: `createTrip` calls `_localDataSource.insertTrip(model)` and immediately returns the result; it then calls `_remoteDataSource.createTrip(model).ignore()` to push to Firestore in the background without blocking the UI.

**May 15 — Destination search.** The Chopper 8 `DestinationApiService` sends GET requests to `https://nominatim.openstreetmap.org/search` with parameters `format=json&addressdetails=1&limit=5`. Results are mapped to `DestinationResult` objects with a `shortLabel` (city + country) and a full `displayName`. The `destinationSearchProvider` is a `FutureProvider.family(query)` — Riverpod caches the result per query string so repeated characters in the search field do not re-fire identical network requests.

**May 16 — UI screens.** `TripsListScreen` uses `LayoutBuilder` to render a 2-column grid on phones and a 3-column grid on tablets/desktop. `TripCard` uses `Image.network` with a `loadingBuilder` that shows a `CircularProgressIndicator` with fractional progress while the image streams in, and an `errorBuilder` that silently falls back to the placeholder icon — no broken-image widget ever shown to the user. `TripDetailScreen` uses a `CustomScrollView` with a `SliverAppBar` that collapses the cover image as the user scrolls.

### Days 6–8 — May 16–18: Planning Feature (Sabina)

**May 16 — Domain.** `PlanItemEntity` defines seven fields — `id`, `tripId`, `type` (enum), `title`, `location`, `durationMinutes`, and `cost` — all immutable via freezed.

**May 17 — Weather integration.** The `WeatherApiService` Chopper client sends GET requests to `api.openweathermap.org/data/2.5/weather`. `WeatherResponse` and its nested classes (`WeatherCondition`, `MainWeather`) are annotated with `@JsonSerializable` for automatic serialisation. The `weatherForCityProvider` checks `AppConstants.openWeatherApiKey` at call time — if the key equals the placeholder string `'YOUR_OPENWEATHER_API_KEY'`, the provider returns `null` immediately. `WeatherCard` renders nothing (a `SizedBox.shrink()`) when `weather == null`, so a missing or invalid API key produces no visible error whatsoever.

**May 17 — Data sources and repository.** `PlanItemLocalDataSource` uses Drift's `watchPlanItemsForTrip(tripId)` which returns a `Stream` — changes to any itinerary item automatically push a new list to all listeners. `PlanItemRemoteDataSource` attaches a Firestore `snapshots()` listener on the `trips/{tripId}/items` sub-collection and calls `_local.upsertPlanItem(model)` for each incoming document. This is the mechanism that enables real-time collaboration: a change made on Device A writes to Firestore, Firestore pushes the change to Device B's listener, the listener upserts into Device B's local Drift database, Drift emits a new stream event, and Device B's UI rebuilds — all in under two seconds on a normal LTE connection.

**May 18 — UI.** `PlanningScreen` uses a `CustomScrollView` with a `SliverList` whose items are grouped by day number (calculated from `trip.startDate`). Each day header is a `SliverPersistentHeader` so it stays pinned as the user scrolls within that day's items. `ItineraryItemScreen` is a single form screen used for both create and edit — it receives an optional `PlanItemEntity?` via `GoRouter`'s `state.extra`, and uses null to determine whether to call `createPlanItemUseCase` or `updatePlanItemUseCase`.

### Days 8–10 — May 19–20: Integration and Bug Fixes (All)

With all three features merged into `dev`, the integration sprint focused on end-to-end testing across the full app. Several issues were identified and fixed:

- **Firebase options not initialised** (Alibek): `main.dart` was calling `Firebase.initializeApp()` without passing `options: DefaultFirebaseOptions.currentPlatform`, causing a runtime crash on devices. Fixed by importing `firebase_options.dart` and passing the generated options object.
- **Missing GoRouter routes** (Alibek): `PlanningScreen` and `ItineraryItemScreen` were not registered in `AppRouter`. Added `Routes.planning(tripId)`, `Routes.createPlanItem(tripId)`, and `Routes.editPlanItem(tripId, itemId)` routes. The create and edit sub-routes (`items/create` before `items/:itemId`) required careful ordering to prevent the router matching `"create"` as an item ID.
- **`unnecessary_underscores` lint warnings** (Ayim): Flutter 3.41 + Dart 3.7 introduced the multi-wildcard `_` syntax. Error builder callbacks that used `(_, __)` were updated to `(_, _)` to remove all seven lint warnings.
- **WeatherCard showing empty Card** (Sabina): The `WeatherCard` was rendering a visible card container even when `weather == null`, producing a blank rectangle. Restructured so the `Card` widget is only constructed inside the `data` branch of `AsyncValue.when`, and only when `weather != null`.

### Day 11 — May 21: Release

The final day involved completing the `README.md` with full setup instructions, architecture diagrams, team contributions table, and branching strategy documentation. The `dev` branch was merged into `main` and tagged as `v1.0.0`. Running `flutter analyze` at this point confirmed **no issues found**.

---

## 5. Key Technical Challenges

### 5.1 `build_runner` Conflict Between Drift and Riverpod

Both `drift_dev` and `riverpod_generator` generate files named `*.g.dart` for the class in the same source file. Having `@DriftDatabase` and `@Riverpod` in the same file caused the generators to overwrite each other's output on every `build_runner` run. The solution was to separate the Drift database class (`app_database.dart` → generates `app_database.g.dart`) from the Riverpod provider (`database_provider.dart` → generates `database_provider.g.dart`).

### 5.2 Offline-First Without Blocking the UI

A naive offline-first implementation would write to local storage and then await the remote call before returning — defeating the purpose of local-first architecture. The chosen pattern of calling `remoteSource.method().ignore()` (discarding the returned Future without awaiting it) means the UI always gets a result in milliseconds while the remote sync proceeds independently. Error handling for the background sync is done via a Firestore listener that corrects any local inconsistencies when connectivity is restored.

### 5.3 GitHub Push Protection Blocking the API Key

During the initial push to GitHub, the push was rejected because an OpenWeatherMap API key had been committed in a source file. The resolution required rewriting the entire commit history using `git filter-branch --tree-filter` with a `sed` substitution across all 33 commits on all five branches. After rewriting, the working-tree file was restored with the real key and marked with `git update-index --skip-worktree` so it would never be staged again.

### 5.4 Real-Time Collaboration Architecture

Firestore's `snapshots()` stream must be set up so that only authorised collaborators receive updates for a given trip. The `TripEntity.sharedWith` list stores the user IDs of all collaborators. `PlanItemRemoteDataSource` attaches a listener only when `trip.sharedWith.contains(currentUserId)`. When a trip is shared (via `ShareTripUseCase`), the new collaborator's user ID is added to `sharedWith` in Firestore, which immediately triggers the listener on the new collaborator's device.

---

## 6. Results

### 6.1 Feature Completeness

| Feature | Status |
|---|---|
| Email/password authentication | ✅ Complete |
| Trip creation with destination autocomplete | ✅ Complete |
| Offline-first local storage (Drift/SQLite) | ✅ Complete |
| Firestore real-time sync | ✅ Complete |
| Day-by-day itinerary with typed items | ✅ Complete |
| Live weather per destination | ✅ Complete |
| Collaborative shared trips | ✅ Complete |
| Auto-generated cover images (30+ cities) | ✅ Complete |
| Light / Dark / System theme toggle | ✅ Complete |
| Responsive grid layout (phone / tablet) | ✅ Complete |

### 6.2 Code Quality

```
flutter analyze — No issues found (65 source files, ~5,200 lines of Dart)
```

All analysis rules from Flutter's recommended lint set pass cleanly, including `unnecessary_underscores`, `prefer_final_locals`, and `avoid_dynamic_calls`.

### 6.3 Repository Statistics

| Metric | Value |
|---|---|
| Total commits | 33 |
| Source files (hand-written) | 65 |
| Generated files (`*.g.dart`, etc.) | ~20 |
| Lines of hand-written Dart | ~5,200 |
| Development duration | 11 days (May 11–21, 2026) |

---

## 7. Conclusion

Travel Planner successfully demonstrates how a team of three developers can build a non-trivial Flutter application in eleven days by combining clean architectural constraints with disciplined Git workflow. Clean Architecture enforced a hard separation between Flutter-dependent and pure-Dart code, allowing Ayim and Sabina to build their data and presentation layers independently without stepping on each other's domain models. The offline-first approach with Drift proved robust — the app is fully functional with no network at all, and the Firestore sync is transparent to the user. Real-time collaboration via Firestore listeners operates in under two seconds in normal network conditions.

If the project were to continue, the natural next steps would be adding image upload (replacing the auto-generated Unsplash cover images with user-chosen photos via `image_picker`), implementing push notifications for collaborative trip changes, and adding an expense summary screen that aggregates `cost` fields from all itinerary items.

---

## References

1. Dart Team. *Dart Programming Language.* https://dart.dev
2. Flutter Team. *Flutter — Build apps for any screen.* https://flutter.dev
3. Riverpod. *A Reactive Caching and Data-binding Framework.* https://riverpod.dev
4. Simone Coriali (Deckweiss). *Drift — Reactive SQLite for Flutter and Dart.* https://drift.simonbinder.eu
5. Firebase. *Cloud Firestore Documentation.* https://firebase.google.com/docs/firestore
6. Firebase. *Firebase Authentication.* https://firebase.google.com/docs/auth
7. GoRouter. *Declarative routing for Flutter.* https://pub.dev/packages/go_router
8. Chopper. *A Dart HTTP client generator inspired by Retrofit.* https://pub.dev/packages/chopper
9. OpenStreetMap. *Nominatim API.* https://nominatim.org/release-docs/develop/api/Search/
10. OpenWeatherMap. *Current Weather Data API.* https://openweathermap.org/current
11. Uncle Bob (Robert C. Martin). *Clean Architecture: A Craftsman's Guide.* Prentice Hall, 2017.

---

*Report prepared by Alibek Assylbekuly, Ayim Pangerey, and Sabina Zhumagalieva*  
*Travel Planner v1.0.0 — github.com/alibek44/travel_planner_app*
