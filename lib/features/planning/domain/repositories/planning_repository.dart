import 'package:travel_planner_app/core/errors/failures.dart';
import 'package:travel_planner_app/core/utils/either.dart';
import 'package:travel_planner_app/features/planning/domain/entities/plan_item_entity.dart';

abstract interface class PlanningRepository {
  Stream<Either<Failure, List<PlanItemEntity>>> watchPlanItems(String tripId);
  Future<Either<Failure, List<PlanItemEntity>>> getPlanItems(String tripId);
  Future<Either<Failure, PlanItemEntity>> createPlanItem(PlanItemEntity item);
  Future<Either<Failure, PlanItemEntity>> updatePlanItem(PlanItemEntity item);
  Future<Either<Failure, void>> deletePlanItem(String id, String tripId);
}
