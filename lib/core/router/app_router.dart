import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:travel_planner_app/features/auth/domain/entities/user_entity.dart';
import 'package:travel_planner_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:travel_planner_app/features/auth/presentation/screens/login_screen.dart';
import 'package:travel_planner_app/features/auth/presentation/screens/register_screen.dart';
import 'package:travel_planner_app/features/planning/domain/entities/plan_item_entity.dart';
import 'package:travel_planner_app/features/planning/presentation/screens/itinerary_item_screen.dart';
import 'package:travel_planner_app/features/planning/presentation/screens/planning_screen.dart';
import 'package:travel_planner_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:travel_planner_app/features/trips/presentation/screens/create_trip_screen.dart';
import 'package:travel_planner_app/features/trips/presentation/screens/trip_detail_screen.dart';
import 'package:travel_planner_app/features/trips/presentation/screens/trips_list_screen.dart';

part 'app_router.g.dart';

// ── Route paths ────────────────────────────────────────────────────────────

abstract final class Routes {
  static const login = '/login';
  static const register = '/register';
  static const home = '/';
  static const createTrip = '/trips/create';
  static const tripDetail = '/trips/:tripId';
  static const planning = '/trips/:tripId/planning';
  static const settings = '/settings';

  static String tripDetailPath(String tripId) => '/trips/$tripId';
  static String planningPath(String tripId) => '/trips/$tripId/planning';
  static String createPlanItemPath(String tripId) =>
      '/trips/$tripId/planning/new';
  static String editPlanItemPath(String tripId, String itemId) =>
      '/trips/$tripId/planning/$itemId';
}

// ── Router provider ────────────────────────────────────────────────────────

@riverpod
GoRouter appRouter(Ref ref) {
  final authListenable = _AuthStateListenable(ref);

  return GoRouter(
    initialLocation: Routes.home,
    refreshListenable: authListenable,
    redirect: (context, state) {
      final isLoggedIn = authListenable.isLoggedIn;
      final loc = state.matchedLocation;
      final isPublic = loc == Routes.login || loc == Routes.register;

      if (!isLoggedIn && !isPublic) return Routes.login;
      if (isLoggedIn && isPublic) return Routes.home;
      return null;
    },
    routes: [
      // ── Auth ──────────────────────────────────────────────────────────
      GoRoute(
        path: Routes.login,
        name: 'login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.register,
        name: 'register',
        builder: (_, _) => const RegisterScreen(),
      ),

      // ── Trips list ────────────────────────────────────────────────────
      GoRoute(
        path: Routes.home,
        name: 'home',
        builder: (_, _) => const TripsListScreen(),
      ),

      // ── Create trip  (must be before :tripId to avoid param collision) ─
      GoRoute(
        path: Routes.createTrip,
        name: 'create-trip',
        builder: (_, _) => const CreateTripScreen(),
      ),

      // ── Trip detail ───────────────────────────────────────────────────
      GoRoute(
        path: Routes.tripDetail,
        name: 'trip-detail',
        builder: (_, state) =>
            TripDetailScreen(tripId: state.pathParameters['tripId']!),
        routes: [
          GoRoute(
            path: 'planning',
            name: 'planning',
            builder: (_, state) => PlanningScreen(
                tripId: state.pathParameters['tripId']!),
            routes: [
              // Create new itinerary item
              GoRoute(
                path: 'new',
                name: 'create-plan-item',
                builder: (_, state) => ItineraryItemScreen(
                  tripId: state.pathParameters['tripId']!,
                ),
              ),
              // Edit existing itinerary item (entity passed as `extra`)
              GoRoute(
                path: ':itemId',
                name: 'edit-plan-item',
                builder: (_, state) => ItineraryItemScreen(
                  tripId: state.pathParameters['tripId']!,
                  item: state.extra as PlanItemEntity?,
                ),
              ),
            ],
          ),
        ],
      ),

      // ── Settings ──────────────────────────────────────────────────────
      GoRoute(
        path: Routes.settings,
        name: 'settings',
        builder: (_, _) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.uri}')),
    ),
  );
}

// ── Auth listenable ────────────────────────────────────────────────────────

class _AuthStateListenable extends ChangeNotifier {
  _AuthStateListenable(Ref ref) {
    ref.listen<AsyncValue<UserEntity?>>(authStateChangesProvider, (_, next) {
      _isLoggedIn = next.valueOrNull != null;
      notifyListeners();
    });
  }

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;
}

