// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trips_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$firebaseFirestoreHash() => r'211c9d7cd91051da8adfacbf85a09b8bad1d41e8';

/// See also [firebaseFirestore].
@ProviderFor(firebaseFirestore)
final firebaseFirestoreProvider = Provider<FirebaseFirestore>.internal(
  firebaseFirestore,
  name: r'firebaseFirestoreProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$firebaseFirestoreHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FirebaseFirestoreRef = ProviderRef<FirebaseFirestore>;
String _$tripLocalDataSourceHash() =>
    r'f7742934aa15b48405a77d0b67a1b607c54f7d6f';

/// See also [tripLocalDataSource].
@ProviderFor(tripLocalDataSource)
final tripLocalDataSourceProvider = Provider<TripLocalDataSource>.internal(
  tripLocalDataSource,
  name: r'tripLocalDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$tripLocalDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TripLocalDataSourceRef = ProviderRef<TripLocalDataSource>;
String _$tripRemoteDataSourceHash() =>
    r'616c0795771cfe535e3542131a01235f29cff40a';

/// See also [tripRemoteDataSource].
@ProviderFor(tripRemoteDataSource)
final tripRemoteDataSourceProvider = Provider<TripRemoteDataSource>.internal(
  tripRemoteDataSource,
  name: r'tripRemoteDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$tripRemoteDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TripRemoteDataSourceRef = ProviderRef<TripRemoteDataSource>;
String _$tripsRepositoryHash() => r'c8f31d67ee264639fef53973f6785f5802ad72cc';

/// See also [tripsRepository].
@ProviderFor(tripsRepository)
final tripsRepositoryProvider = Provider<TripsRepository>.internal(
  tripsRepository,
  name: r'tripsRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$tripsRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TripsRepositoryRef = ProviderRef<TripsRepository>;
String _$getTripsUseCaseHash() => r'd5a69f15fbdbbf17afae53b39550a8c9d0bbe74c';

/// See also [getTripsUseCase].
@ProviderFor(getTripsUseCase)
final getTripsUseCaseProvider = AutoDisposeProvider<GetTripsUseCase>.internal(
  getTripsUseCase,
  name: r'getTripsUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$getTripsUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetTripsUseCaseRef = AutoDisposeProviderRef<GetTripsUseCase>;
String _$createTripUseCaseHash() => r'aa84d7bfd9ccf073d9e66c47721ccfcfa48388f2';

/// See also [createTripUseCase].
@ProviderFor(createTripUseCase)
final createTripUseCaseProvider =
    AutoDisposeProvider<CreateTripUseCase>.internal(
      createTripUseCase,
      name: r'createTripUseCaseProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$createTripUseCaseHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CreateTripUseCaseRef = AutoDisposeProviderRef<CreateTripUseCase>;
String _$deleteTripUseCaseHash() => r'55a4f074a645f83db2166f4cf0d37b4c69885535';

/// See also [deleteTripUseCase].
@ProviderFor(deleteTripUseCase)
final deleteTripUseCaseProvider =
    AutoDisposeProvider<DeleteTripUseCase>.internal(
      deleteTripUseCase,
      name: r'deleteTripUseCaseProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$deleteTripUseCaseHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DeleteTripUseCaseRef = AutoDisposeProviderRef<DeleteTripUseCase>;
String _$shareTripUseCaseHash() => r'9ba6d016d086db17387cd76e3f561b1e80c96a4a';

/// See also [shareTripUseCase].
@ProviderFor(shareTripUseCase)
final shareTripUseCaseProvider = AutoDisposeProvider<ShareTripUseCase>.internal(
  shareTripUseCase,
  name: r'shareTripUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$shareTripUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ShareTripUseCaseRef = AutoDisposeProviderRef<ShareTripUseCase>;
String _$tripsStreamHash() => r'6f21a3c930cea4e1d67f71a937ae051369c1b6c5';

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

/// See also [tripsStream].
@ProviderFor(tripsStream)
const tripsStreamProvider = TripsStreamFamily();

/// See also [tripsStream].
class TripsStreamFamily
    extends Family<AsyncValue<Either<Failure, List<TripEntity>>>> {
  /// See also [tripsStream].
  const TripsStreamFamily();

  /// See also [tripsStream].
  TripsStreamProvider call(String userId) {
    return TripsStreamProvider(userId);
  }

  @override
  TripsStreamProvider getProviderOverride(
    covariant TripsStreamProvider provider,
  ) {
    return call(provider.userId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'tripsStreamProvider';
}

/// See also [tripsStream].
class TripsStreamProvider
    extends AutoDisposeStreamProvider<Either<Failure, List<TripEntity>>> {
  /// See also [tripsStream].
  TripsStreamProvider(String userId)
    : this._internal(
        (ref) => tripsStream(ref as TripsStreamRef, userId),
        from: tripsStreamProvider,
        name: r'tripsStreamProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$tripsStreamHash,
        dependencies: TripsStreamFamily._dependencies,
        allTransitiveDependencies: TripsStreamFamily._allTransitiveDependencies,
        userId: userId,
      );

  TripsStreamProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.userId,
  }) : super.internal();

  final String userId;

  @override
  Override overrideWith(
    Stream<Either<Failure, List<TripEntity>>> Function(TripsStreamRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TripsStreamProvider._internal(
        (ref) => create(ref as TripsStreamRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        userId: userId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<Either<Failure, List<TripEntity>>>
  createElement() {
    return _TripsStreamProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TripsStreamProvider && other.userId == userId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, userId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TripsStreamRef
    on AutoDisposeStreamProviderRef<Either<Failure, List<TripEntity>>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _TripsStreamProviderElement
    extends AutoDisposeStreamProviderElement<Either<Failure, List<TripEntity>>>
    with TripsStreamRef {
  _TripsStreamProviderElement(super.provider);

  @override
  String get userId => (origin as TripsStreamProvider).userId;
}

String _$tripDetailHash() => r'75e81d1cf30ca35a9d7a15c9f492324e901b7ba5';

/// See also [tripDetail].
@ProviderFor(tripDetail)
const tripDetailProvider = TripDetailFamily();

/// See also [tripDetail].
class TripDetailFamily extends Family<AsyncValue<TripEntity?>> {
  /// See also [tripDetail].
  const TripDetailFamily();

  /// See also [tripDetail].
  TripDetailProvider call(String tripId) {
    return TripDetailProvider(tripId);
  }

  @override
  TripDetailProvider getProviderOverride(
    covariant TripDetailProvider provider,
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
  String? get name => r'tripDetailProvider';
}

/// See also [tripDetail].
class TripDetailProvider extends AutoDisposeFutureProvider<TripEntity?> {
  /// See also [tripDetail].
  TripDetailProvider(String tripId)
    : this._internal(
        (ref) => tripDetail(ref as TripDetailRef, tripId),
        from: tripDetailProvider,
        name: r'tripDetailProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$tripDetailHash,
        dependencies: TripDetailFamily._dependencies,
        allTransitiveDependencies: TripDetailFamily._allTransitiveDependencies,
        tripId: tripId,
      );

  TripDetailProvider._internal(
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
    FutureOr<TripEntity?> Function(TripDetailRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TripDetailProvider._internal(
        (ref) => create(ref as TripDetailRef),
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
  AutoDisposeFutureProviderElement<TripEntity?> createElement() {
    return _TripDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TripDetailProvider && other.tripId == tripId;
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
mixin TripDetailRef on AutoDisposeFutureProviderRef<TripEntity?> {
  /// The parameter `tripId` of this provider.
  String get tripId;
}

class _TripDetailProviderElement
    extends AutoDisposeFutureProviderElement<TripEntity?>
    with TripDetailRef {
  _TripDetailProviderElement(super.provider);

  @override
  String get tripId => (origin as TripDetailProvider).tripId;
}

String _$destinationSearchServiceHash() =>
    r'92ea74551570e5de1e3c1c9bac7daca22d2834b9';

/// See also [destinationSearchService].
@ProviderFor(destinationSearchService)
final destinationSearchServiceProvider =
    Provider<DestinationSearchService>.internal(
      destinationSearchService,
      name: r'destinationSearchServiceProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$destinationSearchServiceHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DestinationSearchServiceRef = ProviderRef<DestinationSearchService>;
String _$destinationSearchHash() => r'5dfaabd7aa20553b2bae465a2f96c671c1fc7c96';

/// See also [destinationSearch].
@ProviderFor(destinationSearch)
const destinationSearchProvider = DestinationSearchFamily();

/// See also [destinationSearch].
class DestinationSearchFamily
    extends Family<AsyncValue<List<DestinationResult>>> {
  /// See also [destinationSearch].
  const DestinationSearchFamily();

  /// See also [destinationSearch].
  DestinationSearchProvider call(String query) {
    return DestinationSearchProvider(query);
  }

  @override
  DestinationSearchProvider getProviderOverride(
    covariant DestinationSearchProvider provider,
  ) {
    return call(provider.query);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'destinationSearchProvider';
}

/// See also [destinationSearch].
class DestinationSearchProvider
    extends AutoDisposeFutureProvider<List<DestinationResult>> {
  /// See also [destinationSearch].
  DestinationSearchProvider(String query)
    : this._internal(
        (ref) => destinationSearch(ref as DestinationSearchRef, query),
        from: destinationSearchProvider,
        name: r'destinationSearchProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$destinationSearchHash,
        dependencies: DestinationSearchFamily._dependencies,
        allTransitiveDependencies:
            DestinationSearchFamily._allTransitiveDependencies,
        query: query,
      );

  DestinationSearchProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.query,
  }) : super.internal();

  final String query;

  @override
  Override overrideWith(
    FutureOr<List<DestinationResult>> Function(DestinationSearchRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: DestinationSearchProvider._internal(
        (ref) => create(ref as DestinationSearchRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        query: query,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<DestinationResult>> createElement() {
    return _DestinationSearchProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is DestinationSearchProvider && other.query == query;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, query.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin DestinationSearchRef
    on AutoDisposeFutureProviderRef<List<DestinationResult>> {
  /// The parameter `query` of this provider.
  String get query;
}

class _DestinationSearchProviderElement
    extends AutoDisposeFutureProviderElement<List<DestinationResult>>
    with DestinationSearchRef {
  _DestinationSearchProviderElement(super.provider);

  @override
  String get query => (origin as DestinationSearchProvider).query;
}

String _$tripsNotifierHash() => r'fb451ee9eaf08bc87b90a27848c0bc94a94cb37f';

/// See also [TripsNotifier].
@ProviderFor(TripsNotifier)
final tripsNotifierProvider =
    AutoDisposeNotifierProvider<TripsNotifier, AsyncValue<void>>.internal(
      TripsNotifier.new,
      name: r'tripsNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$tripsNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$TripsNotifier = AutoDisposeNotifier<AsyncValue<void>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
