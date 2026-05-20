import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:travel_planner_app/core/router/app_router.dart';
import 'package:travel_planner_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:travel_planner_app/features/trips/domain/entities/trip_entity.dart';
import 'package:travel_planner_app/features/trips/presentation/providers/trips_providers.dart';
import 'package:travel_planner_app/features/trips/presentation/screens/create_trip_screen.dart';
import 'package:travel_planner_app/features/trips/presentation/widgets/trip_card.dart';
import 'package:travel_planner_app/shared/widgets/app_loading.dart';
import 'package:travel_planner_app/shared/widgets/empty_state.dart';
import 'package:travel_planner_app/shared/widgets/error_view.dart';

class TripsListScreen extends ConsumerStatefulWidget {
  const TripsListScreen({super.key});

  @override
  ConsumerState<TripsListScreen> createState() => _TripsListScreenState();
}

class _TripsListScreenState extends ConsumerState<TripsListScreen> {
  bool _seeded = false;
  bool _imagePatched = false;
  static const _uuid = Uuid();

  // ── Sample trips seeded on first empty load ──────────────────────────────
  Future<void> _seedSampleTrips(String userId) async {
    if (_seeded) return;
    setState(() => _seeded = true);

    final now = DateTime.now();
    final repo = ref.read(tripsRepositoryProvider);

    final samples = [
      TripEntity(
        id: _uuid.v4(),
        userId: userId,
        title: 'Tokyo Adventure',
        destination: 'Tokyo, Japan',
        description:
            'A week exploring ancient temples, futuristic districts, '
            'incredible street food and anime culture.',
        coverImageUrl:
            'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf'
            '?w=600&auto=format&fit=crop',
        startDate: now.add(const Duration(days: 30)),
        endDate: now.add(const Duration(days: 37)),
        createdAt: now,
      ),
      TripEntity(
        id: _uuid.v4(),
        userId: userId,
        title: 'Bali Retreat',
        destination: 'Bali, Indonesia',
        description:
            'Tropical paradise: rice terraces, temple ceremonies, '
            'surf lessons and spa days.',
        coverImageUrl:
            'https://images.unsplash.com/photo-1537996194471-e657df975ab4'
            '?w=600&auto=format&fit=crop',
        startDate: now.add(const Duration(days: 75)),
        endDate: now.add(const Duration(days: 84)),
        createdAt: now,
      ),
    ];

    for (final trip in samples) {
      await repo.createTrip(trip);
    }
  }

  // ── Back-fill cover images for trips created before auto-image was added ───
  Future<void> _patchMissingImages(List<TripEntity> trips) async {
    if (_imagePatched) return;
    setState(() => _imagePatched = true);

    final repo = ref.read(tripsRepositoryProvider);
    for (final trip in trips) {
      if (trip.coverImageUrl != null) continue;
      final label = trip.destination ?? trip.title;
      final patched = trip.copyWith(
        coverImageUrl: tripCoverImageFor(label),
      );
      await repo.updateTrip(patched);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();

    final tripsAsync = ref.watch(tripsStreamProvider(user.id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Trips'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
      body: tripsAsync.when(
        data: (result) => result.fold(
          // ── Error from repository ──────────────────────────────────────
          (failure) => ErrorView(
            message: failure.message,
            onRetry: () => ref.invalidate(tripsStreamProvider(user.id)),
          ),
          (trips) {
            // Auto-seed sample data on first launch when list is empty
            if (trips.isEmpty && !_seeded) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => _seedSampleTrips(user.id),
              );
            }

            // Back-fill cover images for any trip that has none
            if (!_imagePatched &&
                trips.any((t) => t.coverImageUrl == null)) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => _patchMissingImages(trips),
              );
            }

            if (trips.isEmpty) {
              return EmptyState(
                icon: Icons.flight_takeoff_rounded,
                message:
                    'No trips yet.\nTap + to plan your first adventure!',
                action: FilledButton.icon(
                  onPressed: () => context.push(Routes.createTrip),
                  icon: const Icon(Icons.add),
                  label: const Text('New trip'),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async =>
                  ref.invalidate(tripsStreamProvider(user.id)),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount =
                      constraints.maxWidth >= 900 ? 3 : 2;
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                    itemCount: trips.length,
                    itemBuilder: (context, i) => TripCard(
                      trip: trips[i],
                      onTap: () => context
                          .push(Routes.tripDetailPath(trips[i].id)),
                    ),
                  );
                },
              ),
            );
          },
        ),
        // ── Loading state ────────────────────────────────────────────────
        loading: () => const AppLoading(message: 'Loading trips…'),
        // ── Error state ──────────────────────────────────────────────────
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(tripsStreamProvider(user.id)),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.createTrip),
        icon: const Icon(Icons.add),
        label: const Text('New trip'),
      ),
    );
  }
}
