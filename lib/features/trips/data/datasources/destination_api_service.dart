import 'package:chopper/chopper.dart';
import 'package:travel_planner_app/core/errors/exceptions.dart';
import 'package:travel_planner_app/features/trips/data/models/destination_result.dart';

part 'destination_api_service.chopper.dart';

// Nominatim OpenStreetMap geocoding — free, no API key required.
// Base URL: https://nominatim.openstreetmap.org
@ChopperApi()
abstract class DestinationApiService extends ChopperService {
  static DestinationApiService create([ChopperClient? client]) =>
      _$DestinationApiService(client);

  // @GET replaces the deprecated @Get in Chopper 8.x
  @GET(path: '/search')
  Future<Response<dynamic>> rawSearch(
    @Query('q') String query,
    @Query('format') String format,
    @Query('limit') int limit,
    @Query('addressdetails') int addressDetails,
  );
}

// Thin wrapper that parses the raw dynamic response into typed models,
// and owns the ChopperClient lifecycle.
class DestinationSearchService {
  DestinationSearchService._(this._service, this._client);

  final DestinationApiService _service;
  final ChopperClient _client;

  Future<List<DestinationResult>> search(String query) async {
    if (query.trim().length < 3) return const [];

    final response = await _service.rawSearch(query.trim(), 'json', 8, 1);

    if (!response.isSuccessful || response.body == null) {
      throw ServerException(
          'Destination search failed (${response.statusCode})');
    }

    final list = response.body as List<dynamic>;
    return list
        .map((e) => DestinationResult.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  void dispose() => _client.dispose();

  factory DestinationSearchService.create() {
    final client = ChopperClient(
      baseUrl: Uri.parse('https://nominatim.openstreetmap.org'),
      // Pass an unattached service; ChopperClient injects itself as its client.
      services: [DestinationApiService.create()],
      interceptors: [
        HeadersInterceptor({
          'User-Agent': 'TravelPlannerApp/1.0 (flutter)',
          'Accept': 'application/json',
        }),
      ],
      converter: const JsonConverter(),
    );
    return DestinationSearchService._(
      client.getService<DestinationApiService>(),
      client,
    );
  }
}
