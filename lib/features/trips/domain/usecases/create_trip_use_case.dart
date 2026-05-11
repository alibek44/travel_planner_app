import 'package:travel_planner_app/core/errors/failures.dart';
import 'package:travel_planner_app/core/utils/either.dart';
import 'package:travel_planner_app/features/trips/domain/entities/trip_entity.dart';
import 'package:travel_planner_app/features/trips/domain/repositories/trips_repository.dart';

class CreateTripUseCase {
  const CreateTripUseCase(this._repository);

  final TripsRepository _repository;

  Future<Either<Failure, TripEntity>> call({required TripEntity trip}) =>
      _repository.createTrip(trip);
}
