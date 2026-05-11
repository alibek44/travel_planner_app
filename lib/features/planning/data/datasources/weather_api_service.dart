import 'package:chopper/chopper.dart';
import 'package:travel_planner_app/core/constants/app_constants.dart';
import 'package:travel_planner_app/core/errors/exceptions.dart';
import 'package:travel_planner_app/features/planning/data/models/weather_model.dart';

part 'weather_api_service.chopper.dart';

@ChopperApi()
abstract class WeatherApiService extends ChopperService {
  static WeatherApiService create([ChopperClient? client]) =>
      _$WeatherApiService(client);

  @GET(path: '/data/2.5/weather')
  Future<Response<dynamic>> rawWeather(
    @Query('q') String city,
    @Query('appid') String apiKey,
    @Query('units') String units,
  );
}

class WeatherService {
  WeatherService._(this._service, this._client);

  final WeatherApiService _service;
  final ChopperClient _client;

  Future<WeatherResponse?> getWeather(String city) async {
    if (city.trim().isEmpty) return null;
    final response = await _service.rawWeather(
      city.trim(),
      AppConstants.openWeatherApiKey,
      'metric',
    );
    if (!response.isSuccessful || response.body == null) {
      throw ServerException(
          'Weather fetch failed (${response.statusCode})');
    }
    return WeatherResponse.fromJson(
        response.body as Map<String, dynamic>);
  }

  void dispose() => _client.dispose();

  factory WeatherService.create() {
    final client = ChopperClient(
      baseUrl: Uri.parse('https://api.openweathermap.org'),
      services: [WeatherApiService.create()],
      interceptors: [
        HeadersInterceptor({'Accept': 'application/json'}),
      ],
      converter: const JsonConverter(),
    );
    return WeatherService._(
        client.getService<WeatherApiService>(), client);
  }
}
