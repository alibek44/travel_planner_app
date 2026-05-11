import 'package:travel_planner_app/core/errors/failures.dart';
import 'package:travel_planner_app/core/utils/either.dart';
import 'package:travel_planner_app/features/planning/domain/repositories/planning_repository.dart';

class DeletePlanItemUseCase {
  const DeletePlanItemUseCase(this._repository);
  final PlanningRepository _repository;

  Future<Either<Failure, void>> call(
          {required String id, required String tripId}) =>
      _repository.deletePlanItem(id, tripId);
}
