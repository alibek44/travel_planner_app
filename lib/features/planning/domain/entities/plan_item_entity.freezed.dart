// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plan_item_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlanItemEntity {

 String get id; String get tripId; String get title; DateTime get date; String? get notes; String? get location; PlanItemType get type; int? get durationMinutes; double? get cost; String get currency;
/// Create a copy of PlanItemEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanItemEntityCopyWith<PlanItemEntity> get copyWith => _$PlanItemEntityCopyWithImpl<PlanItemEntity>(this as PlanItemEntity, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanItemEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.title, title) || other.title == title)&&(identical(other.date, date) || other.date == date)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.location, location) || other.location == location)&&(identical(other.type, type) || other.type == type)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.cost, cost) || other.cost == cost)&&(identical(other.currency, currency) || other.currency == currency));
}


@override
int get hashCode => Object.hash(runtimeType,id,tripId,title,date,notes,location,type,durationMinutes,cost,currency);

@override
String toString() {
  return 'PlanItemEntity(id: $id, tripId: $tripId, title: $title, date: $date, notes: $notes, location: $location, type: $type, durationMinutes: $durationMinutes, cost: $cost, currency: $currency)';
}


}

/// @nodoc
abstract mixin class $PlanItemEntityCopyWith<$Res>  {
  factory $PlanItemEntityCopyWith(PlanItemEntity value, $Res Function(PlanItemEntity) _then) = _$PlanItemEntityCopyWithImpl;
@useResult
$Res call({
 String id, String tripId, String title, DateTime date, String? notes, String? location, PlanItemType type, int? durationMinutes, double? cost, String currency
});




}
/// @nodoc
class _$PlanItemEntityCopyWithImpl<$Res>
    implements $PlanItemEntityCopyWith<$Res> {
  _$PlanItemEntityCopyWithImpl(this._self, this._then);

  final PlanItemEntity _self;
  final $Res Function(PlanItemEntity) _then;

/// Create a copy of PlanItemEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tripId = null,Object? title = null,Object? date = null,Object? notes = freezed,Object? location = freezed,Object? type = null,Object? durationMinutes = freezed,Object? cost = freezed,Object? currency = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PlanItemType,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as double?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanItemEntity].
extension PlanItemEntityPatterns on PlanItemEntity {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanItemEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanItemEntity() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanItemEntity value)  $default,){
final _that = this;
switch (_that) {
case _PlanItemEntity():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanItemEntity value)?  $default,){
final _that = this;
switch (_that) {
case _PlanItemEntity() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tripId,  String title,  DateTime date,  String? notes,  String? location,  PlanItemType type,  int? durationMinutes,  double? cost,  String currency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanItemEntity() when $default != null:
return $default(_that.id,_that.tripId,_that.title,_that.date,_that.notes,_that.location,_that.type,_that.durationMinutes,_that.cost,_that.currency);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tripId,  String title,  DateTime date,  String? notes,  String? location,  PlanItemType type,  int? durationMinutes,  double? cost,  String currency)  $default,) {final _that = this;
switch (_that) {
case _PlanItemEntity():
return $default(_that.id,_that.tripId,_that.title,_that.date,_that.notes,_that.location,_that.type,_that.durationMinutes,_that.cost,_that.currency);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tripId,  String title,  DateTime date,  String? notes,  String? location,  PlanItemType type,  int? durationMinutes,  double? cost,  String currency)?  $default,) {final _that = this;
switch (_that) {
case _PlanItemEntity() when $default != null:
return $default(_that.id,_that.tripId,_that.title,_that.date,_that.notes,_that.location,_that.type,_that.durationMinutes,_that.cost,_that.currency);case _:
  return null;

}
}

}

/// @nodoc


class _PlanItemEntity implements PlanItemEntity {
  const _PlanItemEntity({required this.id, required this.tripId, required this.title, required this.date, this.notes, this.location, this.type = PlanItemType.other, this.durationMinutes, this.cost, this.currency = 'USD'});
  

@override final  String id;
@override final  String tripId;
@override final  String title;
@override final  DateTime date;
@override final  String? notes;
@override final  String? location;
@override@JsonKey() final  PlanItemType type;
@override final  int? durationMinutes;
@override final  double? cost;
@override@JsonKey() final  String currency;

/// Create a copy of PlanItemEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanItemEntityCopyWith<_PlanItemEntity> get copyWith => __$PlanItemEntityCopyWithImpl<_PlanItemEntity>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanItemEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.title, title) || other.title == title)&&(identical(other.date, date) || other.date == date)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.location, location) || other.location == location)&&(identical(other.type, type) || other.type == type)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.cost, cost) || other.cost == cost)&&(identical(other.currency, currency) || other.currency == currency));
}


@override
int get hashCode => Object.hash(runtimeType,id,tripId,title,date,notes,location,type,durationMinutes,cost,currency);

@override
String toString() {
  return 'PlanItemEntity(id: $id, tripId: $tripId, title: $title, date: $date, notes: $notes, location: $location, type: $type, durationMinutes: $durationMinutes, cost: $cost, currency: $currency)';
}


}

/// @nodoc
abstract mixin class _$PlanItemEntityCopyWith<$Res> implements $PlanItemEntityCopyWith<$Res> {
  factory _$PlanItemEntityCopyWith(_PlanItemEntity value, $Res Function(_PlanItemEntity) _then) = __$PlanItemEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String tripId, String title, DateTime date, String? notes, String? location, PlanItemType type, int? durationMinutes, double? cost, String currency
});




}
/// @nodoc
class __$PlanItemEntityCopyWithImpl<$Res>
    implements _$PlanItemEntityCopyWith<$Res> {
  __$PlanItemEntityCopyWithImpl(this._self, this._then);

  final _PlanItemEntity _self;
  final $Res Function(_PlanItemEntity) _then;

/// Create a copy of PlanItemEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tripId = null,Object? title = null,Object? date = null,Object? notes = freezed,Object? location = freezed,Object? type = null,Object? durationMinutes = freezed,Object? cost = freezed,Object? currency = null,}) {
  return _then(_PlanItemEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PlanItemType,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as double?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
