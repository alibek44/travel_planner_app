import 'package:travel_planner_app/core/errors/failures.dart';
import 'package:travel_planner_app/core/utils/either.dart';
import 'package:travel_planner_app/features/trips/domain/entities/trip_entity.dart';

abstract interface class TripsRepository {
  Stream<Either<Failure, List<TripEntity>>> watchTrips(String userId);
  Future<Either<Failure, List<TripEntity>>> getTrips(String userId);
  Future<Either<Failure, TripEntity>> getTripById(String id);
  Future<Either<Failure, TripEntity>> createTrip(TripEntity trip);
  Future<Either<Failure, TripEntity>> updateTrip(TripEntity trip);
  Future<Either<Failure, void>> deleteTrip(String id);
  // Returns the public share URL for the trip.
  Future<Either<Failure, String>> shareTrip(String tripId, String userId);
}
