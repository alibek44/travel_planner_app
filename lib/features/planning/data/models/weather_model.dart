import 'package:json_annotation/json_annotation.dart';

part 'weather_model.g.dart';

@JsonSerializable()
class WeatherResponse {
  final String name;
  final WeatherMain main;
  final List<WeatherCondition> weather;
  final WeatherWind wind;
  final int dt;

  const WeatherResponse({
    required this.name,
    required this.main,
    required this.weather,
    required this.wind,
    required this.dt,
  });

  factory WeatherResponse.fromJson(Map<String, dynamic> json) =>
      _$WeatherResponseFromJson(json);

  Map<String, dynamic> toJson() => _$WeatherResponseToJson(this);
}

@JsonSerializable()
class WeatherMain {
  final double temp;
  @JsonKey(name: 'feels_like')
  final double feelsLike;
  final int humidity;

  const WeatherMain({
    required this.temp,
    required this.feelsLike,
    required this.humidity,
  });

  factory WeatherMain.fromJson(Map<String, dynamic> json) =>
      _$WeatherMainFromJson(json);

  Map<String, dynamic> toJson() => _$WeatherMainToJson(this);
}

@JsonSerializable()
class WeatherCondition {
  final int id;
  final String main;
  final String description;
  final String icon;

  const WeatherCondition({
    required this.id,
    required this.main,
    required this.description,
    required this.icon,
  });

  factory WeatherCondition.fromJson(Map<String, dynamic> json) =>
      _$WeatherConditionFromJson(json);

  Map<String, dynamic> toJson() => _$WeatherConditionToJson(this);
}

@JsonSerializable()
class WeatherWind {
  final double speed;

  const WeatherWind({required this.speed});

  factory WeatherWind.fromJson(Map<String, dynamic> json) =>
      _$WeatherWindFromJson(json);

  Map<String, dynamic> toJson() => _$WeatherWindToJson(this);
}
