import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_planner_app/features/planning/domain/entities/plan_item_entity.dart';

class ItineraryItemCard extends StatelessWidget {
  const ItineraryItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  final PlanItemEntity item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final timeFmt = DateFormat('HH:mm');

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _iconForType(item.type),
                  size: 20,
                  color: cs.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: tt.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.location != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(Icons.place_outlined,
                              size: 12, color: cs.outline),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              item.location!,
                              style: tt.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (item.cost != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${item.currency} ${item.cost!.toStringAsFixed(2)}',
                        style: tt.labelSmall
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    timeFmt.format(item.date),
                    style:
                        tt.labelMedium?.copyWith(color: cs.primary),
                  ),
                  if (item.durationMinutes != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      _formatDuration(item.durationMinutes!),
                      style: tt.labelSmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
              IconButton(
                icon: Icon(Icons.delete_outline,
                    size: 18, color: cs.outline),
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
                tooltip: 'Delete',
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForType(PlanItemType type) => switch (type) {
        PlanItemType.activity => Icons.local_activity_outlined,
        PlanItemType.accommodation => Icons.hotel_outlined,
        PlanItemType.transport => Icons.directions_outlined,
        PlanItemType.meal => Icons.restaurant_outlined,
        PlanItemType.other => Icons.event_note_outlined,
      };

  String _formatDuration(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }
}
