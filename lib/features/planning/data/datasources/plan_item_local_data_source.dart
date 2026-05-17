import 'package:travel_planner_app/core/database/app_database.dart';
import 'package:travel_planner_app/core/errors/exceptions.dart';
import 'package:travel_planner_app/features/planning/data/models/plan_item_model.dart';

abstract interface class PlanItemLocalDataSource {
  Stream<List<PlanItemModel>> watchItems(String tripId);
  Future<List<PlanItemModel>> getItems(String tripId);
  Future<void> upsertItem(PlanItemModel item);
  Future<void> deleteItem(String id);
  Future<void> upsertAll(List<PlanItemModel> items);
}

class PlanItemLocalDataSourceImpl implements PlanItemLocalDataSource {
  const PlanItemLocalDataSourceImpl(this._db);
  final AppDatabase _db;

  @override
  Stream<List<PlanItemModel>> watchItems(String tripId) => _db
      .watchItemsForTrip(tripId)
      .map((rows) => rows.map(PlanItemModel.fromDrift).toList());

  @override
  Future<List<PlanItemModel>> getItems(String tripId) async {
    try {
      final rows = await _db.getItemsForTrip(tripId);
      return rows.map(PlanItemModel.fromDrift).toList();
    } catch (e) {
      throw CacheException('Failed to load itinerary items: $e');
    }
  }

  @override
  Future<void> upsertItem(PlanItemModel item) async {
    try {
      await _db.upsertItineraryItem(item.toCompanion());
    } catch (e) {
      throw CacheException('Failed to save itinerary item: $e');
    }
  }

  @override
  Future<void> deleteItem(String id) async {
    try {
      await _db.deleteItineraryItem(id);
    } catch (e) {
      throw CacheException('Failed to delete itinerary item: $e');
    }
  }

  @override
  Future<void> upsertAll(List<PlanItemModel> items) async {
    for (final item in items) {
      await upsertItem(item);
    }
  }
}
