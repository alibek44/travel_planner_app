import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// ── Tables ─────────────────────────────────────────────────────────────────

class Trips extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get destination => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get coverImageUrl => text().nullable()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  BoolColumn get isShared => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class ItineraryItems extends Table {
  TextColumn get id => text()();
  TextColumn get tripId =>
      text().references(Trips, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get location => text().nullable()();
  TextColumn get type => text().withDefault(const Constant('other'))();
  DateTimeColumn get date => dateTime()();
  IntColumn get durationMinutes => integer().nullable()();
  RealColumn get cost => real().nullable()();
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class SavedPlaces extends Table {
  TextColumn get id => text()();
  TextColumn get tripId => text()
      .nullable()
      .references(Trips, #id, onDelete: KeyAction.setNull)();
  TextColumn get name => text()();
  TextColumn get address => text().nullable()();
  TextColumn get category => text().nullable()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isVisited => boolean().withDefault(const Constant(false))();
  DateTimeColumn get savedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Database ───────────────────────────────────────────────────────────────

@DriftDatabase(tables: [Trips, ItineraryItems, SavedPlaces])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(trips, trips.isShared);
          }
        },
      );

  // ── Trips ──────────────────────────────────────────────────────────────

  Future<List<Trip>> getTripsForUser(String userId) =>
      (select(trips)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm(expression: t.startDate)]))
          .get();

  Stream<List<Trip>> watchTripsForUser(String userId) =>
      (select(trips)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm(expression: t.startDate)]))
          .watch();

  Future<Trip?> getTripById(String id) =>
      (select(trips)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> upsertTrip(TripsCompanion entry) =>
      into(trips).insertOnConflictUpdate(entry);

  Future<int> deleteTrip(String id) =>
      (delete(trips)..where((t) => t.id.equals(id))).go();

  // ── Itinerary Items ────────────────────────────────────────────────────

  Stream<List<ItineraryItem>> watchItemsForTrip(String tripId) =>
      (select(itineraryItems)
            ..where((i) => i.tripId.equals(tripId))
            ..orderBy([(i) => OrderingTerm(expression: i.date)]))
          .watch();

  Future<List<ItineraryItem>> getItemsForTrip(String tripId) =>
      (select(itineraryItems)
            ..where((i) => i.tripId.equals(tripId))
            ..orderBy([(i) => OrderingTerm(expression: i.date)]))
          .get();

  Future<void> upsertItineraryItem(ItineraryItemsCompanion entry) =>
      into(itineraryItems).insertOnConflictUpdate(entry);

  Future<int> deleteItineraryItem(String id) =>
      (delete(itineraryItems)..where((i) => i.id.equals(id))).go();

  // ── Saved Places ───────────────────────────────────────────────────────

  Stream<List<SavedPlace>> watchSavedPlaces({String? tripId}) {
    final q = select(savedPlaces)
      ..orderBy(
          [(p) => OrderingTerm(expression: p.savedAt, mode: OrderingMode.desc)]);
    if (tripId != null) q.where((p) => p.tripId.equals(tripId));
    return q.watch();
  }

  Future<List<SavedPlace>> getSavedPlaces({String? tripId}) {
    final q = select(savedPlaces)
      ..orderBy(
          [(p) => OrderingTerm(expression: p.savedAt, mode: OrderingMode.desc)]);
    if (tripId != null) q.where((p) => p.tripId.equals(tripId));
    return q.get();
  }

  Future<void> upsertSavedPlace(SavedPlacesCompanion entry) =>
      into(savedPlaces).insertOnConflictUpdate(entry);

  Future<int> deleteSavedPlace(String id) =>
      (delete(savedPlaces)..where((p) => p.id.equals(id))).go();
}

LazyDatabase _openConnection() =>
    LazyDatabase(() async => driftDatabase(name: 'travel_planner'));
