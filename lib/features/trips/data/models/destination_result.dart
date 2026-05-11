class DestinationResult {
  const DestinationResult({
    required this.placeId,
    required this.displayName,
    required this.lat,
    required this.lon,
    this.city,
    this.country,
    this.countryCode,
  });

  final int placeId;
  final String displayName;
  final double lat;
  final double lon;
  final String? city;
  final String? country;
  final String? countryCode;

  // Short label suitable for the destination field (e.g. "Paris, France").
  String get shortLabel {
    final parts = <String>[
      if (city != null && city!.isNotEmpty) city!,
      if (country != null && country!.isNotEmpty) country!,
    ];
    return parts.isNotEmpty ? parts.join(', ') : displayName.split(',').first;
  }

  factory DestinationResult.fromJson(Map<String, dynamic> json) {
    final address = json['address'] as Map<String, dynamic>?;
    return DestinationResult(
      placeId: (json['place_id'] as num).toInt(),
      displayName: json['display_name'] as String,
      lat: double.parse(json['lat'] as String),
      lon: double.parse(json['lon'] as String),
      city: (address?['city'] ??
              address?['town'] ??
              address?['village'] ??
              address?['municipality'])
          ?.toString(),
      country: address?['country']?.toString(),
      countryCode: address?['country_code']?.toString(),
    );
  }
}
