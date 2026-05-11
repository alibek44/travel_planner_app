// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'destination_api_service.dart';

// **************************************************************************
// ChopperGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _$DestinationApiService extends DestinationApiService {
  _$DestinationApiService([ChopperClient? client]) {
    if (client == null) return;
    this.client = client;
  }

  @override
  final Type definitionType = DestinationApiService;

  @override
  Future<Response<dynamic>> rawSearch(
    String query,
    String format,
    int limit,
    int addressDetails,
  ) {
    final Uri $url = Uri.parse('/search');
    final Map<String, dynamic> $params = <String, dynamic>{
      'q': query,
      'format': format,
      'limit': limit,
      'addressdetails': addressDetails,
    };
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
    );
    return client.send<dynamic, dynamic>($request);
  }
}
