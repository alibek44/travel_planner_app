import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_planner_app/core/router/app_router.dart';
import 'package:travel_planner_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:travel_planner_app/features/trips/presentation/providers/trips_providers.dart';
import 'package:travel_planner_app/features/trips/presentation/widgets/trip_card.dart';
import 'package:travel_planner_app/shared/widgets/empty_state.dart';

class TripsListScreen extends ConsumerWidget {
  const TripsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          (failure) => Center(child: Text(failure.message)),
          (trips) {
            if (trips.isEmpty) {
              return EmptyState(
                icon: Icons.flight_takeoff_rounded,
                message: 'No trips yet.\nTap + to plan your first adventure!',
                action: FilledButton.icon(
                  onPressed: () => context.push(Routes.createTrip),
                  icon: const Icon(Icons.add),
                  label: const Text('New trip'),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(tripsStreamProvider(user.id));
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount =
                      constraints.maxWidth >= 900 ? 3 : 2;
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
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
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.createTrip),
        icon: const Icon(Icons.add),
        label: const Text('New trip'),
      ),
    );
  }
}
