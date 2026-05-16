import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:travel_planner_app/core/router/app_router.dart';
import 'package:travel_planner_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:travel_planner_app/features/trips/domain/entities/trip_entity.dart';
import 'package:travel_planner_app/features/trips/presentation/providers/trips_providers.dart';

class TripDetailScreen extends ConsumerWidget {
  const TripDetailScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripAsync = ref.watch(tripDetailProvider(tripId));

    ref.listen<AsyncValue<void>>(tripsNotifierProvider, (_, next) {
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
        return _TripDetailView(trip: trip, tripId: tripId);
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

class _TripDetailView extends ConsumerWidget {
  const _TripDetailView({required this.trip, required this.tripId});

  final TripEntity trip;
  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final fmt = DateFormat('MMMM d, y');
    final user = ref.watch(currentUserProvider);
    final isLoading = ref.watch(tripsNotifierProvider).isLoading;

    Future<void> handleDelete() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete trip?'),
          content: Text('"${trip.title}" will be permanently deleted.'),
          actions: [
            TextButton(
              onPressed: () => ctx.pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: cs.error, foregroundColor: cs.onError),
              onPressed: () => ctx.pop(true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (confirmed == true && context.mounted) {
        await ref.read(tripsNotifierProvider.notifier).deleteTrip(tripId);
        if (context.mounted) context.go(Routes.home);
      }
    }

    Future<void> handleShare() async {
      if (user == null) return;
      final url = await ref
          .read(tripsNotifierProvider.notifier)
          .shareTrip(tripId, user.id);
      if (url != null && context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Share trip'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Anyone with this link can view your trip:'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(url,
                            style:
                                tt.bodySmall?.copyWith(color: cs.primary)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_outlined, size: 18),
                        tooltip: 'Copy',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: url));
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('Link copied'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: ctx.pop,
                child: const Text('Done'),
              ),
            ],
          ),
        );
      }
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: Text(trip.title),
            actions: [
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else ...[
                IconButton(
                  icon: trip.isShared
                      ? const Icon(Icons.people)
                      : const Icon(Icons.people_outline),
                  tooltip: 'Share',
                  onPressed: handleShare,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete',
                  onPressed: handleDelete,
                ),
              ],
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: trip.coverImageUrl != null
                  ? Image.network(
                      trip.coverImageUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) =>
                          progress == null
                              ? child
                              : ColoredBox(color: cs.primaryContainer),
                      errorBuilder: (_, _, _) =>
                          ColoredBox(color: cs.primaryContainer),
                    )
                  : ColoredBox(color: cs.primaryContainer),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList.list(children: [
              // Destination
              if (trip.destination != null)
                _InfoRow(
                  icon: Icons.place_outlined,
                  label: trip.destination!,
                ),
              // Dates
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                label:
                    '${fmt.format(trip.startDate)}  →  ${fmt.format(trip.endDate)}',
              ),
              // Duration
              _InfoRow(
                icon: Icons.access_time_outlined,
                label:
                    '${trip.endDate.difference(trip.startDate).inDays + 1} days',
              ),
              const SizedBox(height: 20),

              // Description
              if (trip.description != null &&
                  trip.description!.isNotEmpty) ...[
                Text('About', style: tt.titleMedium),
                const SizedBox(height: 8),
                Text(trip.description!, style: tt.bodyMedium),
                const SizedBox(height: 24),
              ],

              Text('Itinerary', style: tt.titleMedium),
              const SizedBox(height: 8),
              Text(
                'No itinerary items yet.',
                style:
                    tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ]),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.planningPath(tripId)),
        icon: const Icon(Icons.edit_calendar_outlined),
        label: const Text('Plan'),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: cs.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}
