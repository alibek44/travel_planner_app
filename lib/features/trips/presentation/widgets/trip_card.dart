import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_planner_app/features/trips/domain/entities/trip_entity.dart';

class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip, required this.onTap});

  final TripEntity trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final fmt = DateFormat('MMM d');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover image / placeholder
            Expanded(
              child: trip.coverImageUrl != null
                  ? Image.network(
                      trip.coverImageUrl!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) =>
                          _CoverPlaceholder(cs: cs),
                    )
                  : _CoverPlaceholder(cs: cs),
            ),

            // Details
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    trip.title,
                    style: tt.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  if (trip.destination != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.place_outlined, size: 13, color: cs.primary),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            trip.destination!,
                            style: tt.bodySmall
                                ?.copyWith(color: cs.onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 6),

                  // Date range
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 12, color: cs.outline),
                      const SizedBox(width: 4),
                      Text(
                        '${fmt.format(trip.startDate)} – ${fmt.format(trip.endDate)}',
                        style: tt.labelSmall?.copyWith(color: cs.outline),
                      ),
                      if (trip.isShared) ...[
                        const Spacer(),
                        Icon(Icons.people_outline, size: 14, color: cs.primary),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder({required this.cs});
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: cs.primaryContainer,
        child: Center(
          child: Icon(
            Icons.flight_takeoff_rounded,
            size: 40,
            color: cs.onPrimaryContainer.withValues(alpha: 0.5),
          ),
        ),
      );
}
