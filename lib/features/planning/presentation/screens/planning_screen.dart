import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:travel_planner_app/core/router/app_router.dart';
import 'package:travel_planner_app/features/planning/domain/entities/plan_item_entity.dart';
import 'package:travel_planner_app/features/planning/presentation/providers/planning_providers.dart';
import 'package:travel_planner_app/features/planning/presentation/widgets/itinerary_item_card.dart';
import 'package:travel_planner_app/features/planning/presentation/widgets/weather_card.dart';
import 'package:travel_planner_app/features/trips/presentation/providers/trips_providers.dart';

class PlanningScreen extends ConsumerWidget {
  const PlanningScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripAsync = ref.watch(tripDetailProvider(tripId));

    ref.listen<AsyncValue<void>>(planningNotifierProvider, (_, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(
            content: Text(next.error.toString()),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ));
      }
    });

    return tripAsync.when(
      data: (trip) {
        if (trip == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Trip not found')),
          );
        }

        // Activate collaborative sync when the trip is shared
        if (trip.isShared) {
          ref.watch(collaborativePlanItemsSyncProvider(tripId));
        }

        final itemsAsync =
            ref.watch(planItemsStreamProvider(tripId));
        final isLoading =
            ref.watch(planningNotifierProvider).isLoading;

        return _PlanningView(
          tripId: tripId,
          tripTitle: trip.title,
          destination: trip.destination,
          isShared: trip.isShared,
          itemsAsync: itemsAsync,
          isLoading: isLoading,
          onDeleteItem: (item) =>
              ref.read(planningNotifierProvider.notifier)
                  .deleteItem(item.id, tripId),
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(e.toString())),
      ),
    );
  }
}

// ── Main view ──────────────────────────────────────────────────────────────

class _PlanningView extends StatelessWidget {
  const _PlanningView({
    required this.tripId,
    required this.tripTitle,
    required this.destination,
    required this.isShared,
    required this.itemsAsync,
    required this.isLoading,
    required this.onDeleteItem,
  });

  final String tripId;
  final String tripTitle;
  final String? destination;
  final bool isShared;
  final AsyncValue<dynamic> itemsAsync;
  final bool isLoading;
  final void Function(PlanItemEntity) onDeleteItem;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── App bar ──────────────────────────────────────────────────
          SliverAppBar.large(
            title: Text(tripTitle),
            actions: [
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child:
                        CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
            ],
          ),

          // ── Weather card ─────────────────────────────────────────────
          if (destination != null)
            SliverToBoxAdapter(
              child: WeatherCard(city: destination!),
            ),

          // ── Collaboration banner ─────────────────────────────────────
          if (isShared)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.people_outline,
                        size: 16,
                        color: cs.onSecondaryContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Shared trip — changes sync in real time.',
                        style: tt.bodySmall?.copyWith(
                            color: cs.onSecondaryContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ── Itinerary ────────────────────────────────────────────────
          itemsAsync.when(
            data: (result) {
              final items = (result.isRight
                  ? result.fold((_) => <PlanItemEntity>[], (v) => v)
                  : <PlanItemEntity>[]) as List<PlanItemEntity>;

              if (items.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit_calendar_outlined,
                            size: 56,
                            color: cs.onSurfaceVariant
                                .withValues(alpha: 0.4)),
                        const SizedBox(height: 12),
                        Text('No items yet',
                            style: tt.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Tap + to add your first activity.',
                          style: tt.bodyMedium
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final slots = _buildSlots(items);
              return SliverPadding(
                padding:
                    const EdgeInsets.fromLTRB(20, 4, 20, 100),
                sliver: SliverList.builder(
                  itemCount: slots.length,
                  itemBuilder: (context, i) {
                    final slot = slots[i];
                    return switch (slot) {
                      _DateSlot(:final date) => _DateHeader(date),
                      _ItemSlot(:final item) => ItineraryItemCard(
                          item: item,
                          onTap: () => context.push(
                            Routes.editPlanItemPath(tripId, item.id),
                            extra: item,
                          ),
                          onDelete: () => onDeleteItem(item),
                        ),
                    };
                  },
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              hasScrollBody: false,
              child:
                  Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text(e.toString())),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            context.push(Routes.createPlanItemPath(tripId)),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }

  List<_PlanningSlot> _buildSlots(List<PlanItemEntity> items) {
    final slots = <_PlanningSlot>[];
    DateTime? currentDay;

    for (final item in items) {
      final day = DateTime(
          item.date.year, item.date.month, item.date.day);
      if (currentDay == null ||
          !currentDay.isAtSameMomentAs(day)) {
        currentDay = day;
        slots.add(_DateSlot(day));
      }
      slots.add(_ItemSlot(item));
    }
    return slots;
  }
}

// ── Date header ─────────────────────────────────────────────────────────────

class _DateHeader extends StatelessWidget {
  const _DateHeader(this.date);
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fmt = DateFormat('EEEE, MMMM d');
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Text(
        fmt.format(date),
        style: Theme.of(context)
            .textTheme
            .labelLarge
            ?.copyWith(color: cs.primary),
      ),
    );
  }
}

// ── Slot sealed class ────────────────────────────────────────────────────────

sealed class _PlanningSlot {}

class _DateSlot extends _PlanningSlot {
  _DateSlot(this.date);
  final DateTime date;
}

class _ItemSlot extends _PlanningSlot {
  _ItemSlot(this.item);
  final PlanItemEntity item;
}
