import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:travel_planner_app/core/constants/app_constants.dart';
import 'package:travel_planner_app/core/database/database_provider.dart';
import 'package:travel_planner_app/core/errors/failures.dart';
import 'package:travel_planner_app/core/utils/either.dart';
import 'package:travel_planner_app/features/planning/data/datasources/plan_item_local_data_source.dart';
import 'package:travel_planner_app/features/planning/data/datasources/plan_item_remote_data_source.dart';
import 'package:travel_planner_app/features/planning/data/datasources/weather_api_service.dart';
import 'package:travel_planner_app/features/planning/data/models/weather_model.dart';
import 'package:travel_planner_app/features/planning/data/repositories/planning_repository_impl.dart';
import 'package:travel_planner_app/features/planning/domain/entities/plan_item_entity.dart';
import 'package:travel_planner_app/features/planning/domain/repositories/planning_repository.dart';
import 'package:travel_planner_app/features/planning/domain/usecases/create_plan_item_use_case.dart';
import 'package:travel_planner_app/features/planning/domain/usecases/delete_plan_item_use_case.dart';
import 'package:travel_planner_app/features/planning/domain/usecases/get_plan_items_use_case.dart';
import 'package:travel_planner_app/features/planning/domain/usecases/update_plan_item_use_case.dart';
import 'package:travel_planner_app/features/trips/presentation/providers/trips_providers.dart';

part 'planning_providers.g.dart';

// ── Infrastructure ──────────────────────────────────────────────────────────

@riverpod
PlanItemLocalDataSource planItemLocalDataSource(Ref ref) =>
    PlanItemLocalDataSourceImpl(ref.watch(appDatabaseProvider));

@riverpod
PlanItemRemoteDataSource planItemRemoteDataSource(Ref ref) =>
    PlanItemRemoteDataSourceImpl(ref.watch(firebaseFirestoreProvider));

// ── Repository ──────────────────────────────────────────────────────────────

@riverpod
PlanningRepository planningRepository(Ref ref) => PlanningRepositoryImpl(
      local: ref.watch(planItemLocalDataSourceProvider),
      remote: ref.watch(planItemRemoteDataSourceProvider),
    );

// ── Use cases ──────────────────────────────────────────────────────────────

@riverpod
GetPlanItemsUseCase getPlanItemsUseCase(Ref ref) =>
    GetPlanItemsUseCase(ref.watch(planningRepositoryProvider));

@riverpod
CreatePlanItemUseCase createPlanItemUseCase(Ref ref) =>
    CreatePlanItemUseCase(ref.watch(planningRepositoryProvider));

@riverpod
UpdatePlanItemUseCase updatePlanItemUseCase(Ref ref) =>
    UpdatePlanItemUseCase(ref.watch(planningRepositoryProvider));

@riverpod
DeletePlanItemUseCase deletePlanItemUseCase(Ref ref) =>
    DeletePlanItemUseCase(ref.watch(planningRepositoryProvider));

// ── Plan items stream ──────────────────────────────────────────────────────

@riverpod
Stream<Either<Failure, List<PlanItemEntity>>> planItemsStream(
  Ref ref,
  String tripId,
) =>
    ref.watch(getPlanItemsUseCaseProvider).watch(tripId);

// ── Collaborative real-time sync ───────────────────────────────────────────
// Watch Firestore and mirror to Drift so the local stream auto-updates.

@riverpod
Stream<void> collaborativePlanItemsSync(Ref ref, String tripId) async* {
  final local = ref.watch(planItemLocalDataSourceProvider);
  final remote = ref.watch(planItemRemoteDataSourceProvider);
  await for (final items in remote.watchItems(tripId)) {
    await local.upsertAll(items);
    yield null;
  }
}

// ── Weather ────────────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
WeatherService weatherService(Ref ref) {
  final service = WeatherService.create();
  ref.onDispose(service.dispose);
  return service;
}

@riverpod
Future<WeatherResponse?> weatherForCity(Ref ref, String city) async {
  if (city.trim().isEmpty) return null;
  // Skip the API call when the key is the default placeholder so the UI
  // degrades gracefully and doesn't spam 401 errors to the console.
  if (AppConstants.openWeatherApiKey == 'YOUR_OPENWEATHER_API_KEY') return null;
  try {
    return await ref.watch(weatherServiceProvider).getWeather(city);
  } catch (_) {
    return null;
  }
}

// ── Action notifier ────────────────────────────────────────────────────────

@riverpod
class PlanningNotifier extends _$PlanningNotifier {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> createItem(PlanItemEntity item) async {
    state = const AsyncLoading();
    final result =
        await ref.read(createPlanItemUseCaseProvider).call(item: item);
    state = result.fold(
      (f) => AsyncError(f.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }

  Future<void> updateItem(PlanItemEntity item) async {
    state = const AsyncLoading();
    final result =
        await ref.read(updatePlanItemUseCaseProvider).call(item: item);
    state = result.fold(
      (f) => AsyncError(f.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }

  Future<void> deleteItem(String id, String tripId) async {
    state = const AsyncLoading();
    final result = await ref
        .read(deletePlanItemUseCaseProvider)
        .call(id: id, tripId: tripId);
    state = result.fold(
      (f) => AsyncError(f.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }
}
