// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'planning_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$planItemLocalDataSourceHash() =>
    r'c2569944e98115460d298e267df8baea273e81cf';

/// See also [planItemLocalDataSource].
@ProviderFor(planItemLocalDataSource)
final planItemLocalDataSourceProvider =
    AutoDisposeProvider<PlanItemLocalDataSource>.internal(
      planItemLocalDataSource,
      name: r'planItemLocalDataSourceProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$planItemLocalDataSourceHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PlanItemLocalDataSourceRef =
    AutoDisposeProviderRef<PlanItemLocalDataSource>;
String _$planItemRemoteDataSourceHash() =>
    r'5e6e34d539f7562575b37c75435f05fe5952fd4f';

/// See also [planItemRemoteDataSource].
@ProviderFor(planItemRemoteDataSource)
final planItemRemoteDataSourceProvider =
    AutoDisposeProvider<PlanItemRemoteDataSource>.internal(
      planItemRemoteDataSource,
      name: r'planItemRemoteDataSourceProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$planItemRemoteDataSourceHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PlanItemRemoteDataSourceRef =
    AutoDisposeProviderRef<PlanItemRemoteDataSource>;
String _$planningRepositoryHash() =>
    r'1e449df136d64e02f96326875bd4c22596d5a665';

/// See also [planningRepository].
@ProviderFor(planningRepository)
final planningRepositoryProvider =
    AutoDisposeProvider<PlanningRepository>.internal(
      planningRepository,
      name: r'planningRepositoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$planningRepositoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PlanningRepositoryRef = AutoDisposeProviderRef<PlanningRepository>;
String _$getPlanItemsUseCaseHash() =>
    r'7b722ce091c8c4682315f8a78e91a1ef6d2e1d2e';

/// See also [getPlanItemsUseCase].
@ProviderFor(getPlanItemsUseCase)
final getPlanItemsUseCaseProvider =
    AutoDisposeProvider<GetPlanItemsUseCase>.internal(
      getPlanItemsUseCase,
      name: r'getPlanItemsUseCaseProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$getPlanItemsUseCaseHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetPlanItemsUseCaseRef = AutoDisposeProviderRef<GetPlanItemsUseCase>;
String _$createPlanItemUseCaseHash() =>
    r'af808e6f065d7ac8c124b8191acf494ad23cc6ad';

/// See also [createPlanItemUseCase].
@ProviderFor(createPlanItemUseCase)
final createPlanItemUseCaseProvider =
    AutoDisposeProvider<CreatePlanItemUseCase>.internal(
      createPlanItemUseCase,
      name: r'createPlanItemUseCaseProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$createPlanItemUseCaseHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CreatePlanItemUseCaseRef =
    AutoDisposeProviderRef<CreatePlanItemUseCase>;
String _$updatePlanItemUseCaseHash() =>
    r'4260e09222d0e0c30ecc19d36a1ce21c29198646';

/// See also [updatePlanItemUseCase].
@ProviderFor(updatePlanItemUseCase)
final updatePlanItemUseCaseProvider =
    AutoDisposeProvider<UpdatePlanItemUseCase>.internal(
      updatePlanItemUseCase,
      name: r'updatePlanItemUseCaseProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$updatePlanItemUseCaseHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UpdatePlanItemUseCaseRef =
    AutoDisposeProviderRef<UpdatePlanItemUseCase>;
String _$deletePlanItemUseCaseHash() =>
    r'00e50bff5151fb01aee615fc2d15ac8025dd6ae3';

/// See also [deletePlanItemUseCase].
@ProviderFor(deletePlanItemUseCase)
final deletePlanItemUseCaseProvider =
    AutoDisposeProvider<DeletePlanItemUseCase>.internal(
      deletePlanItemUseCase,
      name: r'deletePlanItemUseCaseProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$deletePlanItemUseCaseHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DeletePlanItemUseCaseRef =
    AutoDisposeProviderRef<DeletePlanItemUseCase>;
String _$planItemsStreamHash() => r'fb635256779984a715d625ff9c11e91b455dbd38';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [planItemsStream].
@ProviderFor(planItemsStream)
const planItemsStreamProvider = PlanItemsStreamFamily();

/// See also [planItemsStream].
class PlanItemsStreamFamily
    extends Family<AsyncValue<Either<Failure, List<PlanItemEntity>>>> {
  /// See also [planItemsStream].
  const PlanItemsStreamFamily();

  /// See also [planItemsStream].
  PlanItemsStreamProvider call(String tripId) {
    return PlanItemsStreamProvider(tripId);
  }

  @override
  PlanItemsStreamProvider getProviderOverride(
    covariant PlanItemsStreamProvider provider,
  ) {
    return call(provider.tripId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'planItemsStreamProvider';
}

/// See also [planItemsStream].
class PlanItemsStreamProvider
    extends AutoDisposeStreamProvider<Either<Failure, List<PlanItemEntity>>> {
  /// See also [planItemsStream].
  PlanItemsStreamProvider(String tripId)
    : this._internal(
        (ref) => planItemsStream(ref as PlanItemsStreamRef, tripId),
        from: planItemsStreamProvider,
        name: r'planItemsStreamProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$planItemsStreamHash,
        dependencies: PlanItemsStreamFamily._dependencies,
        allTransitiveDependencies:
            PlanItemsStreamFamily._allTransitiveDependencies,
        tripId: tripId,
      );

  PlanItemsStreamProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.tripId,
  }) : super.internal();

  final String tripId;

  @override
  Override overrideWith(
    Stream<Either<Failure, List<PlanItemEntity>>> Function(
      PlanItemsStreamRef provider,
    )
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: PlanItemsStreamProvider._internal(
        (ref) => create(ref as PlanItemsStreamRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        tripId: tripId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<Either<Failure, List<PlanItemEntity>>>
  createElement() {
    return _PlanItemsStreamProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is PlanItemsStreamProvider && other.tripId == tripId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, tripId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin PlanItemsStreamRef
    on AutoDisposeStreamProviderRef<Either<Failure, List<PlanItemEntity>>> {
  /// The parameter `tripId` of this provider.
  String get tripId;
}

class _PlanItemsStreamProviderElement
    extends
        AutoDisposeStreamProviderElement<Either<Failure, List<PlanItemEntity>>>
    with PlanItemsStreamRef {
  _PlanItemsStreamProviderElement(super.provider);

  @override
  String get tripId => (origin as PlanItemsStreamProvider).tripId;
}

String _$collaborativePlanItemsSyncHash() =>
    r'e72f08adee6b4bf67e53454b83b097be581659bc';

/// See also [collaborativePlanItemsSync].
@ProviderFor(collaborativePlanItemsSync)
const collaborativePlanItemsSyncProvider = CollaborativePlanItemsSyncFamily();

/// See also [collaborativePlanItemsSync].
class CollaborativePlanItemsSyncFamily extends Family<AsyncValue<void>> {
  /// See also [collaborativePlanItemsSync].
  const CollaborativePlanItemsSyncFamily();

  /// See also [collaborativePlanItemsSync].
  CollaborativePlanItemsSyncProvider call(String tripId) {
    return CollaborativePlanItemsSyncProvider(tripId);
  }

  @override
  CollaborativePlanItemsSyncProvider getProviderOverride(
    covariant CollaborativePlanItemsSyncProvider provider,
  ) {
    return call(provider.tripId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'collaborativePlanItemsSyncProvider';
}

/// See also [collaborativePlanItemsSync].
class CollaborativePlanItemsSyncProvider
    extends AutoDisposeStreamProvider<void> {
  /// See also [collaborativePlanItemsSync].
  CollaborativePlanItemsSyncProvider(String tripId)
    : this._internal(
        (ref) => collaborativePlanItemsSync(
          ref as CollaborativePlanItemsSyncRef,
          tripId,
        ),
        from: collaborativePlanItemsSyncProvider,
        name: r'collaborativePlanItemsSyncProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$collaborativePlanItemsSyncHash,
        dependencies: CollaborativePlanItemsSyncFamily._dependencies,
        allTransitiveDependencies:
            CollaborativePlanItemsSyncFamily._allTransitiveDependencies,
        tripId: tripId,
      );

  CollaborativePlanItemsSyncProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.tripId,
  }) : super.internal();

  final String tripId;

  @override
  Override overrideWith(
    Stream<void> Function(CollaborativePlanItemsSyncRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CollaborativePlanItemsSyncProvider._internal(
        (ref) => create(ref as CollaborativePlanItemsSyncRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        tripId: tripId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<void> createElement() {
    return _CollaborativePlanItemsSyncProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CollaborativePlanItemsSyncProvider &&
        other.tripId == tripId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, tripId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CollaborativePlanItemsSyncRef on AutoDisposeStreamProviderRef<void> {
  /// The parameter `tripId` of this provider.
  String get tripId;
}

class _CollaborativePlanItemsSyncProviderElement
    extends AutoDisposeStreamProviderElement<void>
    with CollaborativePlanItemsSyncRef {
  _CollaborativePlanItemsSyncProviderElement(super.provider);

  @override
  String get tripId => (origin as CollaborativePlanItemsSyncProvider).tripId;
}

String _$weatherServiceHash() => r'7387286683d63f0be6f19fa9326be4343fa9c269';

/// See also [weatherService].
@ProviderFor(weatherService)
final weatherServiceProvider = Provider<WeatherService>.internal(
  weatherService,
  name: r'weatherServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$weatherServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WeatherServiceRef = ProviderRef<WeatherService>;
String _$weatherForCityHash() => r'1c560f0bc90f6f1d0fa756a2035aa83c86834926';

/// See also [weatherForCity].
@ProviderFor(weatherForCity)
const weatherForCityProvider = WeatherForCityFamily();

/// See also [weatherForCity].
class WeatherForCityFamily extends Family<AsyncValue<WeatherResponse?>> {
  /// See also [weatherForCity].
  const WeatherForCityFamily();

  /// See also [weatherForCity].
  WeatherForCityProvider call(String city) {
    return WeatherForCityProvider(city);
  }

  @override
  WeatherForCityProvider getProviderOverride(
    covariant WeatherForCityProvider provider,
  ) {
    return call(provider.city);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'weatherForCityProvider';
}

/// See also [weatherForCity].
class WeatherForCityProvider
    extends AutoDisposeFutureProvider<WeatherResponse?> {
  /// See also [weatherForCity].
  WeatherForCityProvider(String city)
    : this._internal(
        (ref) => weatherForCity(ref as WeatherForCityRef, city),
        from: weatherForCityProvider,
        name: r'weatherForCityProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$weatherForCityHash,
        dependencies: WeatherForCityFamily._dependencies,
        allTransitiveDependencies:
            WeatherForCityFamily._allTransitiveDependencies,
        city: city,
      );

  WeatherForCityProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.city,
  }) : super.internal();

  final String city;

  @override
  Override overrideWith(
    FutureOr<WeatherResponse?> Function(WeatherForCityRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: WeatherForCityProvider._internal(
        (ref) => create(ref as WeatherForCityRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        city: city,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<WeatherResponse?> createElement() {
    return _WeatherForCityProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is WeatherForCityProvider && other.city == city;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, city.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin WeatherForCityRef on AutoDisposeFutureProviderRef<WeatherResponse?> {
  /// The parameter `city` of this provider.
  String get city;
}

class _WeatherForCityProviderElement
    extends AutoDisposeFutureProviderElement<WeatherResponse?>
    with WeatherForCityRef {
  _WeatherForCityProviderElement(super.provider);

  @override
  String get city => (origin as WeatherForCityProvider).city;
}

String _$planningNotifierHash() => r'577a328db469299aaedd7004a35d4316bea37c2d';

/// See also [PlanningNotifier].
@ProviderFor(PlanningNotifier)
final planningNotifierProvider =
    AutoDisposeNotifierProvider<PlanningNotifier, AsyncValue<void>>.internal(
      PlanningNotifier.new,
      name: r'planningNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$planningNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$PlanningNotifier = AutoDisposeNotifier<AsyncValue<void>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
