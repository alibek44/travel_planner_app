import 'package:travel_planner_app/core/errors/exceptions.dart';
import 'package:travel_planner_app/core/errors/failures.dart';
import 'package:travel_planner_app/core/utils/either.dart';
import 'package:travel_planner_app/features/trips/data/datasources/trip_local_data_source.dart';
import 'package:travel_planner_app/features/trips/data/datasources/trip_remote_data_source.dart';
import 'package:travel_planner_app/features/trips/data/models/trip_model.dart';
import 'package:travel_planner_app/features/trips/domain/entities/trip_entity.dart';
import 'package:travel_planner_app/features/trips/domain/repositories/trips_repository.dart';

class TripsRepositoryImpl implements TripsRepository {
  const TripsRepositoryImpl({
    required this.local,
    required this.remote,
  });

  final TripLocalDataSource local;
  final TripRemoteDataSource remote;

  // ── Read ────────────────────────────────────────────────────────────────────

  @override
  Stream<Either<Failure, List<TripEntity>>> watchTrips(String userId) =>
      local.watchTrips(userId).map(
            (models) =>
                Right<Failure, List<TripEntity>>(models.map((m) => m.toEntity()).toList()),
          );

  @override
  Future<Either<Failure, List<TripEntity>>> getTrips(String userId) async {
    // Kick off a background Firestore sync without blocking the caller.
    _syncFromRemote(userId);
    try {
      final models = await local.getTrips(userId);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TripEntity>> getTripById(String id) async {
    try {
      final model = await local.getTripById(id);
      if (model == null) return Left(CacheFailure('Trip not found'));
      return Right(model.toEntity());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  // ── Write ───────────────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, TripEntity>> createTrip(TripEntity trip) async {
    final model = TripModel.fromEntity(trip);
    try {
      // Write locally first — UI updates instantly via stream.
      await local.upsertTrip(model);
      // Sync to Firestore in background; failure doesn't affect the user.
      remote.upsertTrip(trip.userId, model).ignore();
      return Right(trip);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TripEntity>> updateTrip(TripEntity trip) async {
    final model = TripModel.fromEntity(trip);
    try {
      await local.upsertTrip(model);
      remote.upsertTrip(trip.userId, model).ignore();
      return Right(trip);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTrip(String id) async {
    try {
      // Look up userId before deleting so we can remove from Firestore too.
      final model = await local.getTripById(id);
      await local.deleteTrip(id);
      if (model != null) {
        remote.deleteTrip(model.userId, id).ignore();
      }
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  // ── Share ───────────────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, String>> shareTrip(
      String tripId, String userId) async {
    try {
      final model = await local.getTripById(tripId);
      if (model == null) return Left(CacheFailure('Trip not found'));

      final shared = TripModel(
        id: model.id,
        userId: model.userId,
        title: model.title,
        startDate: model.startDate,
        endDate: model.endDate,
        destination: model.destination,
        description: model.description,
        coverImageUrl: model.coverImageUrl,
        isShared: true,
        createdAt: model.createdAt,
        updatedAt: DateTime.now(),
      );

      await local.upsertTrip(shared);
      await remote.setShared(userId, tripId, isShared: true);

      final shareUrl = 'https://travelplanner.app/trips/$tripId';
      return Right(shareUrl);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  // ── Internal sync ───────────────────────────────────────────────────────────

  Future<void> _syncFromRemote(String userId) async {
    try {
      final remoteModels = await remote.getTrips(userId);
      for (final model in remoteModels) {
        await local.upsertTrip(model);
      }
    } catch (_) {
      // Offline or Firestore error — local data is still valid.
    }
  }
}
