// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'photo_api_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PhotoApiModel {

 int get pk; String? get title; String? get description; DateTime? get createdDate; Object? get geom; String? get image; String? get thumbnail; int? get user; int? get album;
/// Create a copy of PhotoApiModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoApiModelCopyWith<PhotoApiModel> get copyWith => _$PhotoApiModelCopyWithImpl<PhotoApiModel>(this as PhotoApiModel, _$identity);

  /// Serializes this PhotoApiModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoApiModel&&(identical(other.pk, pk) || other.pk == pk)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.createdDate, createdDate) || other.createdDate == createdDate)&&const DeepCollectionEquality().equals(other.geom, geom)&&(identical(other.image, image) || other.image == image)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.user, user) || other.user == user)&&(identical(other.album, album) || other.album == album));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pk,title,description,createdDate,const DeepCollectionEquality().hash(geom),image,thumbnail,user,album);

@override
String toString() {
  return 'PhotoApiModel(pk: $pk, title: $title, description: $description, createdDate: $createdDate, geom: $geom, image: $image, thumbnail: $thumbnail, user: $user, album: $album)';
}


}

/// @nodoc
abstract mixin class $PhotoApiModelCopyWith<$Res>  {
  factory $PhotoApiModelCopyWith(PhotoApiModel value, $Res Function(PhotoApiModel) _then) = _$PhotoApiModelCopyWithImpl;
@useResult
$Res call({
 int pk, String? title, String? description, DateTime? createdDate, Object? geom, String? image, String? thumbnail, int? user, int? album
});




}
/// @nodoc
class _$PhotoApiModelCopyWithImpl<$Res>
    implements $PhotoApiModelCopyWith<$Res> {
  _$PhotoApiModelCopyWithImpl(this._self, this._then);

  final PhotoApiModel _self;
  final $Res Function(PhotoApiModel) _then;

/// Create a copy of PhotoApiModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pk = null,Object? title = freezed,Object? description = freezed,Object? createdDate = freezed,Object? geom = freezed,Object? image = freezed,Object? thumbnail = freezed,Object? user = freezed,Object? album = freezed,}) {
  return _then(_self.copyWith(
pk: null == pk ? _self.pk : pk // ignore: cast_nullable_to_non_nullable
as int,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,createdDate: freezed == createdDate ? _self.createdDate : createdDate // ignore: cast_nullable_to_non_nullable
as DateTime?,geom: freezed == geom ? _self.geom : geom ,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as int?,album: freezed == album ? _self.album : album // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PhotoApiModel].
extension PhotoApiModelPatterns on PhotoApiModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhotoApiModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhotoApiModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhotoApiModel value)  $default,){
final _that = this;
switch (_that) {
case _PhotoApiModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhotoApiModel value)?  $default,){
final _that = this;
switch (_that) {
case _PhotoApiModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int pk,  String? title,  String? description,  DateTime? createdDate,  Object? geom,  String? image,  String? thumbnail,  int? user,  int? album)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhotoApiModel() when $default != null:
return $default(_that.pk,_that.title,_that.description,_that.createdDate,_that.geom,_that.image,_that.thumbnail,_that.user,_that.album);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int pk,  String? title,  String? description,  DateTime? createdDate,  Object? geom,  String? image,  String? thumbnail,  int? user,  int? album)  $default,) {final _that = this;
switch (_that) {
case _PhotoApiModel():
return $default(_that.pk,_that.title,_that.description,_that.createdDate,_that.geom,_that.image,_that.thumbnail,_that.user,_that.album);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int pk,  String? title,  String? description,  DateTime? createdDate,  Object? geom,  String? image,  String? thumbnail,  int? user,  int? album)?  $default,) {final _that = this;
switch (_that) {
case _PhotoApiModel() when $default != null:
return $default(_that.pk,_that.title,_that.description,_that.createdDate,_that.geom,_that.image,_that.thumbnail,_that.user,_that.album);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PhotoApiModel extends PhotoApiModel {
  const _PhotoApiModel({required this.pk, this.title, this.description, this.createdDate, this.geom, this.image, this.thumbnail, this.user, this.album}): super._();
  factory _PhotoApiModel.fromJson(Map<String, dynamic> json) => _$PhotoApiModelFromJson(json);

@override final  int pk;
@override final  String? title;
@override final  String? description;
@override final  DateTime? createdDate;
@override final  Object? geom;
@override final  String? image;
@override final  String? thumbnail;
@override final  int? user;
@override final  int? album;

/// Create a copy of PhotoApiModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotoApiModelCopyWith<_PhotoApiModel> get copyWith => __$PhotoApiModelCopyWithImpl<_PhotoApiModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PhotoApiModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoApiModel&&(identical(other.pk, pk) || other.pk == pk)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.createdDate, createdDate) || other.createdDate == createdDate)&&const DeepCollectionEquality().equals(other.geom, geom)&&(identical(other.image, image) || other.image == image)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.user, user) || other.user == user)&&(identical(other.album, album) || other.album == album));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pk,title,description,createdDate,const DeepCollectionEquality().hash(geom),image,thumbnail,user,album);

@override
String toString() {
  return 'PhotoApiModel(pk: $pk, title: $title, description: $description, createdDate: $createdDate, geom: $geom, image: $image, thumbnail: $thumbnail, user: $user, album: $album)';
}


}

/// @nodoc
abstract mixin class _$PhotoApiModelCopyWith<$Res> implements $PhotoApiModelCopyWith<$Res> {
  factory _$PhotoApiModelCopyWith(_PhotoApiModel value, $Res Function(_PhotoApiModel) _then) = __$PhotoApiModelCopyWithImpl;
@override @useResult
$Res call({
 int pk, String? title, String? description, DateTime? createdDate, Object? geom, String? image, String? thumbnail, int? user, int? album
});




}
/// @nodoc
class __$PhotoApiModelCopyWithImpl<$Res>
    implements _$PhotoApiModelCopyWith<$Res> {
  __$PhotoApiModelCopyWithImpl(this._self, this._then);

  final _PhotoApiModel _self;
  final $Res Function(_PhotoApiModel) _then;

/// Create a copy of PhotoApiModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pk = null,Object? title = freezed,Object? description = freezed,Object? createdDate = freezed,Object? geom = freezed,Object? image = freezed,Object? thumbnail = freezed,Object? user = freezed,Object? album = freezed,}) {
  return _then(_PhotoApiModel(
pk: null == pk ? _self.pk : pk // ignore: cast_nullable_to_non_nullable
as int,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,createdDate: freezed == createdDate ? _self.createdDate : createdDate // ignore: cast_nullable_to_non_nullable
as DateTime?,geom: freezed == geom ? _self.geom : geom ,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as int?,album: freezed == album ? _self.album : album // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
