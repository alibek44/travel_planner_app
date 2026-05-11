import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_entity.freezed.dart';

@freezed
sealed class TripEntity with _$TripEntity {
  const factory TripEntity({
    required String id,
    required String userId,
    required String title,
    required DateTime startDate,
    required DateTime endDate,
    String? destination,
    String? description,
    String? coverImageUrl,
    @Default(false) bool isShared,
    DateTime? createdAt,
  }) = _TripEntity;
}
