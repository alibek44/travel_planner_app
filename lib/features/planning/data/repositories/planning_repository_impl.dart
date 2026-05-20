import 'package:travel_planner_app/core/errors/exceptions.dart';
import 'package:travel_planner_app/core/errors/failures.dart';
import 'package:travel_planner_app/core/utils/either.dart';
import 'package:travel_planner_app/features/planning/data/datasources/plan_item_local_data_source.dart';
import 'package:travel_planner_app/features/planning/data/datasources/plan_item_remote_data_source.dart';
import 'package:travel_planner_app/features/planning/data/models/plan_item_model.dart';
import 'package:travel_planner_app/features/planning/domain/entities/plan_item_entity.dart';
import 'package:travel_planner_app/features/planning/domain/repositories/planning_repository.dart';

class PlanningRepositoryImpl implements PlanningRepository {
  const PlanningRepositoryImpl({
    required this.local,
    required this.remote,
  });

  final PlanItemLocalDataSource local;
  final PlanItemRemoteDataSource remote;

  @override
  Stream<Either<Failure, List<PlanItemEntity>>> watchPlanItems(
      String tripId) {
    return local.watchItems(tripId).map(
          (items) => Right<Failure, List<PlanItemEntity>>(
            items.map((m) => m.toEntity()).toList(),
          ),
        );
  }

  @override
  Future<Either<Failure, List<PlanItemEntity>>> getPlanItems(
      String tripId) async {
    try {
      final items = await local.getItems(tripId);
      _syncFromRemote(tripId).ignore();
      return Right(items.map((m) => m.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PlanItemEntity>> createPlanItem(
      PlanItemEntity item) async {
    try {
      final model = PlanItemModel.fromEntity(item);
      await local.upsertItem(model);
      remote.upsertItem(model).ignore();
      return Right(item);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PlanItemEntity>> updatePlanItem(
      PlanItemEntity item) async {
    try {
      final model = PlanItemModel.fromEntity(item);
      await local.upsertItem(model);
      remote.upsertItem(model).ignore();
      return Right(item);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePlanItem(
      String id, String tripId) async {
    try {
      await local.deleteItem(id);
      remote.deleteItem(tripId, id).ignore();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // Guard against the race where Firestore emits an empty snapshot before
  // the server data arrives, which would silently wipe valid local rows.
  // We skip the upsert when the remote list is empty AND local already
  // has data — only overwrite when remote has authoritative items.
  Future<void> _syncFromRemote(String tripId) async {
    try {
      final remote = await this.remote.watchItems(tripId).first;
      if (remote.isEmpty) {
        final local = await this.local.getItems(tripId);
        if (local.isNotEmpty) return; // local data is authoritative; skip
      }
      await local.upsertAll(remote);
    } catch (_) {}
  }
}
