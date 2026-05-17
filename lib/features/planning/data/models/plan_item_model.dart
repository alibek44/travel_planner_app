import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart' show Value;
import 'package:travel_planner_app/core/database/app_database.dart';
import 'package:travel_planner_app/features/planning/domain/entities/plan_item_entity.dart';

class PlanItemModel {
  const PlanItemModel({
    required this.id,
    required this.tripId,
    required this.title,
    required this.date,
    this.notes,
    this.location,
    required this.type,
    this.durationMinutes,
    this.cost,
    required this.currency,
    required this.createdAt,
  });

  final String id;
  final String tripId;
  final String title;
  final DateTime date;
  final String? notes;
  final String? location;
  final String type;
  final int? durationMinutes;
  final double? cost;
  final String currency;
  final DateTime createdAt;

  factory PlanItemModel.fromDrift(ItineraryItem row) => PlanItemModel(
        id: row.id,
        tripId: row.tripId,
        title: row.title,
        date: row.date,
        notes: row.notes,
        location: row.location,
        type: row.type,
        durationMinutes: row.durationMinutes,
        cost: row.cost,
        currency: row.currency,
        createdAt: row.createdAt,
      );

  factory PlanItemModel.fromFirestore(
          String id, Map<String, dynamic> data) =>
      PlanItemModel(
        id: id,
        tripId: data['tripId'] as String,
        title: data['title'] as String,
        date: (data['date'] as Timestamp).toDate(),
        notes: data['notes'] as String?,
        location: data['location'] as String?,
        type: data['type'] as String? ?? 'other',
        durationMinutes: data['durationMinutes'] as int?,
        cost: (data['cost'] as num?)?.toDouble(),
        currency: data['currency'] as String? ?? 'USD',
        createdAt: (data['createdAt'] as Timestamp?)?.toDate() ??
            DateTime.now(),
      );

  factory PlanItemModel.fromEntity(PlanItemEntity entity) => PlanItemModel(
        id: entity.id,
        tripId: entity.tripId,
        title: entity.title,
        date: entity.date,
        notes: entity.notes,
        location: entity.location,
        type: entity.type.name,
        durationMinutes: entity.durationMinutes,
        cost: entity.cost,
        currency: entity.currency,
        createdAt: DateTime.now(),
      );

  ItineraryItemsCompanion toCompanion() => ItineraryItemsCompanion(
        id: Value(id),
        tripId: Value(tripId),
        title: Value(title),
        date: Value(date),
        notes: Value(notes),
        location: Value(location),
        type: Value(type),
        durationMinutes: Value(durationMinutes),
        cost: Value(cost),
        currency: Value(currency),
      );

  Map<String, dynamic> toFirestore() => {
        'tripId': tripId,
        'title': title,
        'date': Timestamp.fromDate(date),
        'notes': notes,
        'location': location,
        'type': type,
        'durationMinutes': durationMinutes,
        'cost': cost,
        'currency': currency,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  PlanItemEntity toEntity() => PlanItemEntity(
        id: id,
        tripId: tripId,
        title: title,
        date: date,
        notes: notes,
        location: location,
        type: PlanItemType.values.firstWhere(
          (e) => e.name == type,
          orElse: () => PlanItemType.other,
        ),
        durationMinutes: durationMinutes,
        cost: cost,
        currency: currency,
      );
}
