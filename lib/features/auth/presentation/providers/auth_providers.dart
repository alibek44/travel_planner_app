import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:travel_planner_app/features/auth/data/datasources/firebase_auth_data_source.dart';
import 'package:travel_planner_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:travel_planner_app/features/auth/domain/entities/user_entity.dart';
import 'package:travel_planner_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:travel_planner_app/features/auth/domain/usecases/login_use_case.dart';
import 'package:travel_planner_app/features/auth/domain/usecases/logout_use_case.dart';
import 'package:travel_planner_app/features/auth/domain/usecases/register_use_case.dart';

part 'auth_providers.g.dart';

// ── Infrastructure ─────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
fb.FirebaseAuth firebaseAuth(Ref ref) => fb.FirebaseAuth.instance;

@Riverpod(keepAlive: true)
FirebaseAuthDataSource firebaseAuthDataSource(Ref ref) =>
    FirebaseAuthDataSourceImpl(ref.watch(firebaseAuthProvider));

// ── Repository ─────────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) =>
    AuthRepositoryImpl(ref.watch(firebaseAuthDataSourceProvider));

// ── Auth state stream ───────────────────────────────────────────────────────
// keepAlive so the router's _AuthStateListenable is never torn down.

@Riverpod(keepAlive: true)
Stream<UserEntity?> authStateChanges(Ref ref) =>
    ref.watch(authRepositoryProvider).authStateChanges;

// Convenience: current user as a synchronous nullable value.
@Riverpod(keepAlive: true)
UserEntity? currentUser(Ref ref) =>
    ref.watch(authStateChangesProvider).valueOrNull;

// ── Use cases ──────────────────────────────────────────────────────────────

@riverpod
LoginUseCase loginUseCase(Ref ref) =>
    LoginUseCase(ref.watch(authRepositoryProvider));

@riverpod
RegisterUseCase registerUseCase(Ref ref) =>
    RegisterUseCase(ref.watch(authRepositoryProvider));

@riverpod
LogoutUseCase logoutUseCase(Ref ref) =>
    LogoutUseCase(ref.watch(authRepositoryProvider));

// ── Auth notifier ──────────────────────────────────────────────────────────
// Owns the loading / error state for login, register, logout actions.
// Auto-disposed so errors clear when the auth screens are popped.

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    final result = await ref
        .read(loginUseCaseProvider)
        .call(email: email, password: password);
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }

  Future<void> register(String email, String password) async {
    state = const AsyncLoading();
    final result = await ref
        .read(registerUseCaseProvider)
        .call(email: email, password: password);
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    final result = await ref.read(logoutUseCaseProvider).call();
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }
}
