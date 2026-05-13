import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings_entity.freezed.dart';

@freezed
sealed class SettingsEntity with _$SettingsEntity {
  const factory SettingsEntity({
    @Default(false) bool isDarkMode,
    @Default('en') String locale,
    @Default('USD') String currency,
  }) = _SettingsEntity;
}
