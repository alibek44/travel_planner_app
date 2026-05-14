import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart' show Value;
import 'package:travel_planner_app/core/database/app_database.dart';
import 'package:travel_planner_app/features/trips/domain/entities/trip_entity.dart';

class TripModel {
  const TripModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.startDate,
    required this.endDate,
    this.destination,
    this.description,
    this.coverImageUrl,
    this.isShared = false,
    required this.createdAt,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  final String id;
  final String userId;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final String? destination;
  final String? description;
  final String? coverImageUrl;
  final bool isShared;
  final DateTime createdAt;
  final DateTime updatedAt;

  // ── Drift ─────────────────────────────────────────────────────────────────

  factory TripModel.fromDrift(Trip row) => TripModel(
        id: row.id,
        userId: row.userId,
        title: row.title,
        startDate: row.startDate,
        endDate: row.endDate,
        destination: row.destination,
        description: row.description,
        coverImageUrl: row.coverImageUrl,
        isShared: row.isShared,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  TripsCompanion toCompanion() => TripsCompanion(
        id: Value(id),
        userId: Value(userId),
        title: Value(title),
        startDate: Value(startDate),
        endDate: Value(endDate),
        destination: Value(destination),
        description: Value(description),
        coverImageUrl: Value(coverImageUrl),
        isShared: Value(isShared),
        createdAt: Value(createdAt),
        updatedAt: Value(updatedAt),
      );

  // ── Firestore ──────────────────────────────────────────────────────────────

  factory TripModel.fromFirestore(String id, Map<String, dynamic> data) =>
      TripModel(
        id: id,
        userId: data['userId'] as String,
        title: data['title'] as String,
        startDate: (data['startDate'] as Timestamp).toDate(),
        endDate: (data['endDate'] as Timestamp).toDate(),
        destination: data['destination'] as String?,
        description: data['description'] as String?,
        coverImageUrl: data['coverImageUrl'] as String?,
        isShared: data['isShared'] as bool? ?? false,
        createdAt: data['createdAt'] != null
            ? (data['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
        updatedAt: data['updatedAt'] != null
            ? (data['updatedAt'] as Timestamp).toDate()
            : DateTime.now(),
      );

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'title': title,
        'startDate': Timestamp.fromDate(startDate),
        'endDate': Timestamp.fromDate(endDate),
        'destination': destination,
        'description': description,
        'coverImageUrl': coverImageUrl,
        'isShared': isShared,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  // ── Entity ─────────────────────────────────────────────────────────────────

  factory TripModel.fromEntity(TripEntity entity) => TripModel(
        id: entity.id,
        userId: entity.userId,
        title: entity.title,
        startDate: entity.startDate,
        endDate: entity.endDate,
        destination: entity.destination,
        description: entity.description,
        coverImageUrl: entity.coverImageUrl,
        isShared: entity.isShared,
        createdAt: entity.createdAt ?? DateTime.now(),
      );

  TripEntity toEntity() => TripEntity(
        id: id,
        userId: userId,
        title: title,
        startDate: startDate,
        endDate: endDate,
        destination: destination,
        description: description,
        coverImageUrl: coverImageUrl,
        isShared: isShared,
        createdAt: createdAt,
      );
}
