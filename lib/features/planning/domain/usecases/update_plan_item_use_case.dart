import 'package:travel_planner_app/core/errors/failures.dart';
import 'package:travel_planner_app/core/utils/either.dart';
import 'package:travel_planner_app/features/planning/domain/entities/plan_item_entity.dart';
import 'package:travel_planner_app/features/planning/domain/repositories/planning_repository.dart';

class UpdatePlanItemUseCase {
  const UpdatePlanItemUseCase(this._repository);
  final PlanningRepository _repository;

  Future<Either<Failure, PlanItemEntity>> call(
          {required PlanItemEntity item}) =>
      _repository.updatePlanItem(item);
}
