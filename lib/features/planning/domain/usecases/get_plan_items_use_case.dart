import 'package:travel_planner_app/core/errors/failures.dart';
import 'package:travel_planner_app/core/utils/either.dart';
import 'package:travel_planner_app/features/planning/domain/entities/plan_item_entity.dart';
import 'package:travel_planner_app/features/planning/domain/repositories/planning_repository.dart';

class GetPlanItemsUseCase {
  const GetPlanItemsUseCase(this._repository);
  final PlanningRepository _repository;

  Stream<Either<Failure, List<PlanItemEntity>>> watch(String tripId) =>
      _repository.watchPlanItems(tripId);

  Future<Either<Failure, List<PlanItemEntity>>> call(String tripId) =>
      _repository.getPlanItems(tripId);
}
