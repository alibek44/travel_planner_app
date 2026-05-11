import 'package:travel_planner_app/core/errors/failures.dart';
import 'package:travel_planner_app/core/utils/either.dart';
import 'package:travel_planner_app/features/trips/domain/repositories/trips_repository.dart';

class ShareTripUseCase {
  const ShareTripUseCase(this._repository);

  final TripsRepository _repository;

  Future<Either<Failure, String>> call({
    required String tripId,
    required String userId,
  }) =>
      _repository.shareTrip(tripId, userId);
}
