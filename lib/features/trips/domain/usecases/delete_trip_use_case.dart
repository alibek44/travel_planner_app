import 'package:travel_planner_app/core/errors/failures.dart';
import 'package:travel_planner_app/core/utils/either.dart';
import 'package:travel_planner_app/features/trips/domain/repositories/trips_repository.dart';

class DeleteTripUseCase {
  const DeleteTripUseCase(this._repository);

  final TripsRepository _repository;

  Future<Either<Failure, void>> call({required String tripId}) =>
      _repository.deleteTrip(tripId);
}
