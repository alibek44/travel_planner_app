import 'package:travel_planner_app/core/database/app_database.dart';
import 'package:travel_planner_app/features/trips/data/models/trip_model.dart';

abstract interface class TripLocalDataSource {
  Stream<List<TripModel>> watchTrips(String userId);
  Future<List<TripModel>> getTrips(String userId);
  Future<TripModel?> getTripById(String id);
  Future<void> upsertTrip(TripModel model);
  Future<void> deleteTrip(String id);
}

class TripLocalDataSourceImpl implements TripLocalDataSource {
  const TripLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<TripModel>> watchTrips(String userId) => _db
      .watchTripsForUser(userId)
      .map((rows) => rows.map(TripModel.fromDrift).toList());

  @override
  Future<List<TripModel>> getTrips(String userId) async {
    final rows = await _db.getTripsForUser(userId);
    return rows.map(TripModel.fromDrift).toList();
  }

  @override
  Future<TripModel?> getTripById(String id) async {
    final row = await _db.getTripById(id);
    return row != null ? TripModel.fromDrift(row) : null;
  }

  @override
  Future<void> upsertTrip(TripModel model) =>
      _db.upsertTrip(model.toCompanion());

  @override
  Future<void> deleteTrip(String id) => _db.deleteTrip(id);
}
