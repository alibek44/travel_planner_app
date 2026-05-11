import 'package:freezed_annotation/freezed_annotation.dart';

part 'plan_item_entity.freezed.dart';

@freezed
sealed class PlanItemEntity with _$PlanItemEntity {
  const factory PlanItemEntity({
    required String id,
    required String tripId,
    required String title,
    required DateTime date,
    String? notes,
    String? location,
    @Default(PlanItemType.other) PlanItemType type,
    int? durationMinutes,
    double? cost,
    @Default('USD') String currency,
  }) = _PlanItemEntity;
}

enum PlanItemType { activity, accommodation, transport, meal, other }
