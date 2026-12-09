// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticesState {

 NoticeFeed get feed; Map<String, Object> get pendingReads; Map<String, Object> get pendingUnreads; Set<String> get pendingBulkIds; bool get isRefreshing;
/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesStateCopyWith<NoticesState> get copyWith => _$NoticesStateCopyWithImpl<NoticesState>(this as NoticesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesState&&(identical(other.feed, _this.feed) || other.feed == _this.feed)&&const DeepCollectionEquality().equals(other.pendingReads, _this.pendingReads)&&const DeepCollectionEquality().equals(other.pendingUnreads, _this.pendingUnreads)&&const DeepCollectionEquality().equals(other.pendingBulkIds, _this.pendingBulkIds)&&(identical(other.isRefreshing, _this.isRefreshing) || other.isRefreshing == _this.isRefreshing));
}


@override
int get hashCode {
  final _this = this as NoticesState;
  return Object.hash(runtimeType,_this.feed,const DeepCollectionEquality().hash(_this.pendingReads),const DeepCollectionEquality().hash(_this.pendingUnreads),const DeepCollectionEquality().hash(_this.pendingBulkIds),_this.isRefreshing);
}

@override
String toString() {
  final _this = this as NoticesState;
  return 'NoticesState(feed: ${_this.feed}, pendingReads: ${_this.pendingReads}, pendingUnreads: ${_this.pendingUnreads}, pendingBulkIds: ${_this.pendingBulkIds}, isRefreshing: ${_this.isRefreshing})';
}


}

/// @nodoc
abstract mixin class $NoticesStateCopyWith<$Res>  {
  factory $NoticesStateCopyWith(NoticesState value, $Res Function(NoticesState) _then) = _$NoticesStateCopyWithImpl;
@useResult
$Res call({
 NoticeFeed feed, Map<String, Object> pendingReads, Map<String, Object> pendingUnreads, Set<String> pendingBulkIds, bool isRefreshing
});


$NoticeFeedCopyWith<$Res> get feed;

}
/// @nodoc
class _$NoticesStateCopyWithImpl<$Res>
    implements $NoticesStateCopyWith<$Res> {
  _$NoticesStateCopyWithImpl(this._self, this._then);

  final NoticesState _self;
  final $Res Function(NoticesState) _then;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? feed = null,Object? pendingReads = null,Object? pendingUnreads = null,Object? pendingBulkIds = null,Object? isRefreshing = null,}) {
  return _then(NoticesState(
feed: null == feed ? _self.feed : feed // ignore: cast_nullable_to_non_nullable
as NoticeFeed,pendingReads: null == pendingReads ? _self.pendingReads : pendingReads // ignore: cast_nullable_to_non_nullable
as Map<String, Object>,pendingUnreads: null == pendingUnreads ? _self.pendingUnreads : pendingUnreads // ignore: cast_nullable_to_non_nullable
as Map<String, Object>,pendingBulkIds: null == pendingBulkIds ? _self.pendingBulkIds : pendingBulkIds // ignore: cast_nullable_to_non_nullable
as Set<String>,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoticeFeedCopyWith<$Res> get feed {
  
  return $NoticeFeedCopyWith<$Res>(_self.feed, (value) {
    return _then(_self.copyWith(feed: value));
  });
}
}


/// Adds pattern-matching-related methods to [NoticesState].
extension NoticesStatePatterns on NoticesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesState value)  $default,){
final _that = this;
switch (_that) {
case _NoticesState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NoticeFeed feed,  Map<String, Object> pendingReads,  Map<String, Object> pendingUnreads,  Set<String> pendingBulkIds,  bool isRefreshing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that.feed,_that.pendingReads,_that.pendingUnreads,_that.pendingBulkIds,_that.isRefreshing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NoticeFeed feed,  Map<String, Object> pendingReads,  Map<String, Object> pendingUnreads,  Set<String> pendingBulkIds,  bool isRefreshing)  $default,) {final _that = this;
switch (_that) {
case _NoticesState():
return $default(_that.feed,_that.pendingReads,_that.pendingUnreads,_that.pendingBulkIds,_that.isRefreshing);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NoticeFeed feed,  Map<String, Object> pendingReads,  Map<String, Object> pendingUnreads,  Set<String> pendingBulkIds,  bool isRefreshing)?  $default,) {final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that.feed,_that.pendingReads,_that.pendingUnreads,_that.pendingBulkIds,_that.isRefreshing);case _:
  return null;

}
}

}

/// @nodoc


class _NoticesState extends NoticesState {
  const _NoticesState({required this.feed,  Map<String, Object> pendingReads = const {},  Map<String, Object> pendingUnreads = const {},  Set<String> pendingBulkIds = const {}, this.isRefreshing = false}): _pendingReads = pendingReads,_pendingUnreads = pendingUnreads,_pendingBulkIds = pendingBulkIds,super._();
  

@override final  NoticeFeed feed;
 final  Map<String, Object> _pendingReads;
@override@JsonKey() Map<String, Object> get pendingReads {
  if (_pendingReads is EqualUnmodifiableMapView) return _pendingReads;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pendingReads);
}

 final  Map<String, Object> _pendingUnreads;
@override@JsonKey() Map<String, Object> get pendingUnreads {
  if (_pendingUnreads is EqualUnmodifiableMapView) return _pendingUnreads;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pendingUnreads);
}

 final  Set<String> _pendingBulkIds;
@override@JsonKey() Set<String> get pendingBulkIds {
  if (_pendingBulkIds is EqualUnmodifiableSetView) return _pendingBulkIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pendingBulkIds);
}

@override@JsonKey() final  bool isRefreshing;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesStateCopyWith<_NoticesState> get copyWith => __$NoticesStateCopyWithImpl<_NoticesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesState&&(identical(other.feed, feed) || other.feed == feed)&&const DeepCollectionEquality().equals(other.pendingReads, _pendingReads)&&const DeepCollectionEquality().equals(other.pendingUnreads, _pendingUnreads)&&const DeepCollectionEquality().equals(other.pendingBulkIds, _pendingBulkIds)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,feed,const DeepCollectionEquality().hash(_pendingReads),const DeepCollectionEquality().hash(_pendingUnreads),const DeepCollectionEquality().hash(_pendingBulkIds),isRefreshing);
}

@override
String toString() {
    return 'NoticesState(feed: $feed, pendingReads: $pendingReads, pendingUnreads: $pendingUnreads, pendingBulkIds: $pendingBulkIds, isRefreshing: $isRefreshing)';
}


}

/// @nodoc
abstract mixin class _$NoticesStateCopyWith<$Res> implements $NoticesStateCopyWith<$Res> {
  factory _$NoticesStateCopyWith(_NoticesState value, $Res Function(_NoticesState) _then) = __$NoticesStateCopyWithImpl;
@override @useResult
$Res call({
 NoticeFeed feed, Map<String, Object> pendingReads, Map<String, Object> pendingUnreads, Set<String> pendingBulkIds, bool isRefreshing
});


@override $NoticeFeedCopyWith<$Res> get feed;

}
/// @nodoc
class __$NoticesStateCopyWithImpl<$Res>
    implements _$NoticesStateCopyWith<$Res> {
  __$NoticesStateCopyWithImpl(this._self, this._then);

  final _NoticesState _self;
  final $Res Function(_NoticesState) _then;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? feed = null,Object? pendingReads = null,Object? pendingUnreads = null,Object? pendingBulkIds = null,Object? isRefreshing = null,}) {
  return _then(_NoticesState(
feed: null == feed ? _self.feed : feed // ignore: cast_nullable_to_non_nullable
as NoticeFeed,pendingReads: null == pendingReads ? _self._pendingReads : pendingReads // ignore: cast_nullable_to_non_nullable
as Map<String, Object>,pendingUnreads: null == pendingUnreads ? _self._pendingUnreads : pendingUnreads // ignore: cast_nullable_to_non_nullable
as Map<String, Object>,pendingBulkIds: null == pendingBulkIds ? _self._pendingBulkIds : pendingBulkIds // ignore: cast_nullable_to_non_nullable
as Set<String>,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoticeFeedCopyWith<$Res> get feed {
  
  return $NoticeFeedCopyWith<$Res>(_self.feed, (value) {
    return _then(_self.copyWith(feed: value));
  });
}
}

// dart format on
