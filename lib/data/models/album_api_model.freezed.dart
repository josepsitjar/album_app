// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'album_api_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AlbumApiModel {

 int get pk; String get title; String? get description; String? get image; int? get user; List<int> get photos;
/// Create a copy of AlbumApiModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlbumApiModelCopyWith<AlbumApiModel> get copyWith => _$AlbumApiModelCopyWithImpl<AlbumApiModel>(this as AlbumApiModel, _$identity);

  /// Serializes this AlbumApiModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlbumApiModel&&(identical(other.pk, pk) || other.pk == pk)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.image, image) || other.image == image)&&(identical(other.user, user) || other.user == user)&&const DeepCollectionEquality().equals(other.photos, photos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pk,title,description,image,user,const DeepCollectionEquality().hash(photos));

@override
String toString() {
  return 'AlbumApiModel(pk: $pk, title: $title, description: $description, image: $image, user: $user, photos: $photos)';
}


}

/// @nodoc
abstract mixin class $AlbumApiModelCopyWith<$Res>  {
  factory $AlbumApiModelCopyWith(AlbumApiModel value, $Res Function(AlbumApiModel) _then) = _$AlbumApiModelCopyWithImpl;
@useResult
$Res call({
 int pk, String title, String? description, String? image, int? user, List<int> photos
});




}
/// @nodoc
class _$AlbumApiModelCopyWithImpl<$Res>
    implements $AlbumApiModelCopyWith<$Res> {
  _$AlbumApiModelCopyWithImpl(this._self, this._then);

  final AlbumApiModel _self;
  final $Res Function(AlbumApiModel) _then;

/// Create a copy of AlbumApiModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pk = null,Object? title = null,Object? description = freezed,Object? image = freezed,Object? user = freezed,Object? photos = null,}) {
  return _then(_self.copyWith(
pk: null == pk ? _self.pk : pk // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as int?,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [AlbumApiModel].
extension AlbumApiModelPatterns on AlbumApiModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlbumApiModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlbumApiModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlbumApiModel value)  $default,){
final _that = this;
switch (_that) {
case _AlbumApiModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlbumApiModel value)?  $default,){
final _that = this;
switch (_that) {
case _AlbumApiModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int pk,  String title,  String? description,  String? image,  int? user,  List<int> photos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlbumApiModel() when $default != null:
return $default(_that.pk,_that.title,_that.description,_that.image,_that.user,_that.photos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int pk,  String title,  String? description,  String? image,  int? user,  List<int> photos)  $default,) {final _that = this;
switch (_that) {
case _AlbumApiModel():
return $default(_that.pk,_that.title,_that.description,_that.image,_that.user,_that.photos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int pk,  String title,  String? description,  String? image,  int? user,  List<int> photos)?  $default,) {final _that = this;
switch (_that) {
case _AlbumApiModel() when $default != null:
return $default(_that.pk,_that.title,_that.description,_that.image,_that.user,_that.photos);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AlbumApiModel extends AlbumApiModel {
  const _AlbumApiModel({required this.pk, required this.title, this.description, this.image, this.user, final  List<int> photos = const <int>[]}): _photos = photos,super._();
  factory _AlbumApiModel.fromJson(Map<String, dynamic> json) => _$AlbumApiModelFromJson(json);

@override final  int pk;
@override final  String title;
@override final  String? description;
@override final  String? image;
@override final  int? user;
 final  List<int> _photos;
@override@JsonKey() List<int> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}


/// Create a copy of AlbumApiModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlbumApiModelCopyWith<_AlbumApiModel> get copyWith => __$AlbumApiModelCopyWithImpl<_AlbumApiModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AlbumApiModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlbumApiModel&&(identical(other.pk, pk) || other.pk == pk)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.image, image) || other.image == image)&&(identical(other.user, user) || other.user == user)&&const DeepCollectionEquality().equals(other._photos, _photos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pk,title,description,image,user,const DeepCollectionEquality().hash(_photos));

@override
String toString() {
  return 'AlbumApiModel(pk: $pk, title: $title, description: $description, image: $image, user: $user, photos: $photos)';
}


}

/// @nodoc
abstract mixin class _$AlbumApiModelCopyWith<$Res> implements $AlbumApiModelCopyWith<$Res> {
  factory _$AlbumApiModelCopyWith(_AlbumApiModel value, $Res Function(_AlbumApiModel) _then) = __$AlbumApiModelCopyWithImpl;
@override @useResult
$Res call({
 int pk, String title, String? description, String? image, int? user, List<int> photos
});




}
/// @nodoc
class __$AlbumApiModelCopyWithImpl<$Res>
    implements _$AlbumApiModelCopyWith<$Res> {
  __$AlbumApiModelCopyWithImpl(this._self, this._then);

  final _AlbumApiModel _self;
  final $Res Function(_AlbumApiModel) _then;

/// Create a copy of AlbumApiModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pk = null,Object? title = null,Object? description = freezed,Object? image = freezed,Object? user = freezed,Object? photos = null,}) {
  return _then(_AlbumApiModel(
pk: null == pk ? _self.pk : pk // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as int?,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}

// dart format on
