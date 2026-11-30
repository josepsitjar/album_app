// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paginated_photos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaginatedPhotos {

 List<Photo> get items; int get totalCount; String? get nextUrl;
/// Create a copy of PaginatedPhotos
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaginatedPhotosCopyWith<PaginatedPhotos> get copyWith => _$PaginatedPhotosCopyWithImpl<PaginatedPhotos>(this as PaginatedPhotos, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaginatedPhotos&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.nextUrl, nextUrl) || other.nextUrl == nextUrl));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),totalCount,nextUrl);

@override
String toString() {
  return 'PaginatedPhotos(items: $items, totalCount: $totalCount, nextUrl: $nextUrl)';
}


}

/// @nodoc
abstract mixin class $PaginatedPhotosCopyWith<$Res>  {
  factory $PaginatedPhotosCopyWith(PaginatedPhotos value, $Res Function(PaginatedPhotos) _then) = _$PaginatedPhotosCopyWithImpl;
@useResult
$Res call({
 List<Photo> items, int totalCount, String? nextUrl
});




}
/// @nodoc
class _$PaginatedPhotosCopyWithImpl<$Res>
    implements $PaginatedPhotosCopyWith<$Res> {
  _$PaginatedPhotosCopyWithImpl(this._self, this._then);

  final PaginatedPhotos _self;
  final $Res Function(PaginatedPhotos) _then;

/// Create a copy of PaginatedPhotos
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? totalCount = null,Object? nextUrl = freezed,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Photo>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,nextUrl: freezed == nextUrl ? _self.nextUrl : nextUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaginatedPhotos].
extension PaginatedPhotosPatterns on PaginatedPhotos {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaginatedPhotos value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaginatedPhotos() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaginatedPhotos value)  $default,){
final _that = this;
switch (_that) {
case _PaginatedPhotos():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaginatedPhotos value)?  $default,){
final _that = this;
switch (_that) {
case _PaginatedPhotos() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Photo> items,  int totalCount,  String? nextUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaginatedPhotos() when $default != null:
return $default(_that.items,_that.totalCount,_that.nextUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Photo> items,  int totalCount,  String? nextUrl)  $default,) {final _that = this;
switch (_that) {
case _PaginatedPhotos():
return $default(_that.items,_that.totalCount,_that.nextUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Photo> items,  int totalCount,  String? nextUrl)?  $default,) {final _that = this;
switch (_that) {
case _PaginatedPhotos() when $default != null:
return $default(_that.items,_that.totalCount,_that.nextUrl);case _:
  return null;

}
}

}

/// @nodoc


class _PaginatedPhotos extends PaginatedPhotos {
  const _PaginatedPhotos({final  List<Photo> items = const <Photo>[], this.totalCount = 0, this.nextUrl}): _items = items,super._();
  

 final  List<Photo> _items;
@override@JsonKey() List<Photo> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  int totalCount;
@override final  String? nextUrl;

/// Create a copy of PaginatedPhotos
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaginatedPhotosCopyWith<_PaginatedPhotos> get copyWith => __$PaginatedPhotosCopyWithImpl<_PaginatedPhotos>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaginatedPhotos&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.nextUrl, nextUrl) || other.nextUrl == nextUrl));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totalCount,nextUrl);

@override
String toString() {
  return 'PaginatedPhotos(items: $items, totalCount: $totalCount, nextUrl: $nextUrl)';
}


}

/// @nodoc
abstract mixin class _$PaginatedPhotosCopyWith<$Res> implements $PaginatedPhotosCopyWith<$Res> {
  factory _$PaginatedPhotosCopyWith(_PaginatedPhotos value, $Res Function(_PaginatedPhotos) _then) = __$PaginatedPhotosCopyWithImpl;
@override @useResult
$Res call({
 List<Photo> items, int totalCount, String? nextUrl
});




}
/// @nodoc
class __$PaginatedPhotosCopyWithImpl<$Res>
    implements _$PaginatedPhotosCopyWith<$Res> {
  __$PaginatedPhotosCopyWithImpl(this._self, this._then);

  final _PaginatedPhotos _self;
  final $Res Function(_PaginatedPhotos) _then;

/// Create a copy of PaginatedPhotos
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totalCount = null,Object? nextUrl = freezed,}) {
  return _then(_PaginatedPhotos(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Photo>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,nextUrl: freezed == nextUrl ? _self.nextUrl : nextUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
