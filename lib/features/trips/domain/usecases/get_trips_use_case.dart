import 'package:travel_planner_app/core/errors/failures.dart';
import 'package:travel_planner_app/core/utils/either.dart';
import 'package:travel_planner_app/features/trips/domain/entities/trip_entity.dart';
import 'package:travel_planner_app/features/trips/domain/repositories/trips_repository.dart';

class GetTripsUseCase {
  const GetTripsUseCase(this._repository);

  final TripsRepository _repository;

  Stream<Either<Failure, List<TripEntity>>> watch({required String userId}) =>
      _repository.watchTrips(userId);

  Future<Either<Failure, List<TripEntity>>> call({required String userId}) =>
      _repository.getTrips(userId);
}
