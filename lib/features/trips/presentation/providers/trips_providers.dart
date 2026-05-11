import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:travel_planner_app/core/database/database_provider.dart';
import 'package:travel_planner_app/core/errors/failures.dart';
import 'package:travel_planner_app/core/utils/either.dart';
import 'package:travel_planner_app/features/trips/data/datasources/destination_api_service.dart';
import 'package:travel_planner_app/features/trips/data/datasources/trip_local_data_source.dart';
import 'package:travel_planner_app/features/trips/data/datasources/trip_remote_data_source.dart';
import 'package:travel_planner_app/features/trips/data/models/destination_result.dart';
import 'package:travel_planner_app/features/trips/data/repositories/trips_repository_impl.dart';
import 'package:travel_planner_app/features/trips/domain/entities/trip_entity.dart';
import 'package:travel_planner_app/features/trips/domain/repositories/trips_repository.dart';
import 'package:travel_planner_app/features/trips/domain/usecases/create_trip_use_case.dart';
import 'package:travel_planner_app/features/trips/domain/usecases/delete_trip_use_case.dart';
import 'package:travel_planner_app/features/trips/domain/usecases/get_trips_use_case.dart';
import 'package:travel_planner_app/features/trips/domain/usecases/share_trip_use_case.dart';

part 'trips_providers.g.dart';

// ── Infrastructure ─────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
FirebaseFirestore firebaseFirestore(Ref ref) => FirebaseFirestore.instance;

@Riverpod(keepAlive: true)
TripLocalDataSource tripLocalDataSource(Ref ref) =>
    TripLocalDataSourceImpl(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
TripRemoteDataSource tripRemoteDataSource(Ref ref) =>
    TripRemoteDataSourceImpl(ref.watch(firebaseFirestoreProvider));

// ── Repository ──────────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
TripsRepository tripsRepository(Ref ref) => TripsRepositoryImpl(
      local: ref.watch(tripLocalDataSourceProvider),
      remote: ref.watch(tripRemoteDataSourceProvider),
    );

// ── Use cases ──────────────────────────────────────────────────────────────

@riverpod
GetTripsUseCase getTripsUseCase(Ref ref) =>
    GetTripsUseCase(ref.watch(tripsRepositoryProvider));

@riverpod
CreateTripUseCase createTripUseCase(Ref ref) =>
    CreateTripUseCase(ref.watch(tripsRepositoryProvider));

@riverpod
DeleteTripUseCase deleteTripUseCase(Ref ref) =>
    DeleteTripUseCase(ref.watch(tripsRepositoryProvider));

@riverpod
ShareTripUseCase shareTripUseCase(Ref ref) =>
    ShareTripUseCase(ref.watch(tripsRepositoryProvider));

// ── Trips stream — Drift real-time ─────────────────────────────────────────

@riverpod
Stream<Either<Failure, List<TripEntity>>> tripsStream(
  Ref ref,
  String userId,
) =>
    ref.watch(getTripsUseCaseProvider).watch(userId: userId);

// Single trip by id (re-reads from local on change).
@riverpod
Future<TripEntity?> tripDetail(Ref ref, String tripId) async {
  final result =
      await ref.watch(tripsRepositoryProvider).getTripById(tripId);
  return result.fold((_) => null, (e) => e);
}

// ── Destination search via Chopper / Nominatim ─────────────────────────────

@Riverpod(keepAlive: true)
DestinationSearchService destinationSearchService(Ref ref) {
  final service = DestinationSearchService.create();
  ref.onDispose(service.dispose);
  return service;
}

@riverpod
Future<List<DestinationResult>> destinationSearch(
  Ref ref,
  String query,
) async {
  if (query.trim().length < 3) return const [];
  return ref.watch(destinationSearchServiceProvider).search(query);
}

// ── Action notifier ─────────────────────────────────────────────────────────
// Holds loading/error state for create, delete, share actions.
// Auto-disposed so errors reset when the caller screen is popped.

@riverpod
class TripsNotifier extends _$TripsNotifier {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> createTrip(TripEntity trip) async {
    state = const AsyncLoading();
    final result =
        await ref.read(createTripUseCaseProvider).call(trip: trip);
    state = result.fold(
      (f) => AsyncError(f.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }

  Future<void> deleteTrip(String tripId) async {
    state = const AsyncLoading();
    final result =
        await ref.read(deleteTripUseCaseProvider).call(tripId: tripId);
    state = result.fold(
      (f) => AsyncError(f.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }

  // Returns the share URL on success, null on failure.
  Future<String?> shareTrip(String tripId, String userId) async {
    state = const AsyncLoading();
    final result = await ref
        .read(shareTripUseCaseProvider)
        .call(tripId: tripId, userId: userId);
    return result.fold(
      (f) {
        state = AsyncError(f.message, StackTrace.current);
        return null;
      },
      (url) {
        state = const AsyncData(null);
        return url;
      },
    );
  }
}
