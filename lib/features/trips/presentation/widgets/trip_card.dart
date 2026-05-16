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
            // ── Cover image ───────────────────────────────────────────────
            Expanded(
              child: trip.coverImageUrl != null
                  ? Image.network(
                      trip.coverImageUrl!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      // Smooth fade-in while loading
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return _CoverPlaceholder(
                          cs: cs,
                          child: CircularProgressIndicator(
                            value: progress.expectedTotalBytes != null
                                ? progress.cumulativeBytesLoaded /
                                    progress.expectedTotalBytes!
                                : null,
                            strokeWidth: 2,
                            color: cs.onPrimaryContainer.withValues(alpha: 0.6),
                          ),
                        );
                      },
                      errorBuilder: (_, _, _) => _CoverPlaceholder(cs: cs),
                    )
                  : _CoverPlaceholder(cs: cs),
            ),

            // ── Details ───────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                        Icon(Icons.place_outlined,
                            size: 13, color: cs.primary),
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

                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 12, color: cs.outline),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${fmt.format(trip.startDate)} – ${fmt.format(trip.endDate)}',
                          style: tt.labelSmall?.copyWith(color: cs.outline),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (trip.isShared)
                        Icon(Icons.people_outline,
                            size: 14, color: cs.primary),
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

// ── Cover placeholder / loading background ─────────────────────────────────

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder({required this.cs, this.child});

  final ColorScheme cs;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
        child: ColoredBox(
          color: cs.primaryContainer,
          child: Center(
            child: child ??
                Icon(
                  Icons.flight_takeoff_rounded,
                  size: 40,
                  color: cs.onPrimaryContainer.withValues(alpha: 0.5),
                ),
          ),
        ),
      );
}
