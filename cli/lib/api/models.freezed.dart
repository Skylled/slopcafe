// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AddNoteResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'open_notes_for_agent') int get openNotesForAgent;@JsonKey(name: 'open_notes_for_operator') int get openNotesForOperator;@JsonKey(name: 'note') DocumentNote get note;
/// Create a copy of AddNoteResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddNoteResponseCopyWith<AddNoteResponse> get copyWith => _$AddNoteResponseCopyWithImpl<AddNoteResponse>(this as AddNoteResponse, _$identity);

  /// Serializes this AddNoteResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddNoteResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,openNotesForAgent,openNotesForOperator,note);

@override
String toString() {
  return 'AddNoteResponse(publicId: $publicId, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, note: $note)';
}


}

/// @nodoc
abstract mixin class $AddNoteResponseCopyWith<$Res>  {
  factory $AddNoteResponseCopyWith(AddNoteResponse value, $Res Function(AddNoteResponse) _then) = _$AddNoteResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'note') DocumentNote note
});


$DocumentNoteCopyWith<$Res> get note;

}
/// @nodoc
class _$AddNoteResponseCopyWithImpl<$Res>
    implements $AddNoteResponseCopyWith<$Res> {
  _$AddNoteResponseCopyWithImpl(this._self, this._then);

  final AddNoteResponse _self;
  final $Res Function(AddNoteResponse) _then;

/// Create a copy of AddNoteResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? note = null,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as DocumentNote,
  ));
}
/// Create a copy of AddNoteResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DocumentNoteCopyWith<$Res> get note {
  
  return $DocumentNoteCopyWith<$Res>(_self.note, (value) {
    return _then(_self.copyWith(note: value));
  });
}
}


/// Adds pattern-matching-related methods to [AddNoteResponse].
extension AddNoteResponsePatterns on AddNoteResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddNoteResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddNoteResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddNoteResponse value)  $default,){
final _that = this;
switch (_that) {
case _AddNoteResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddNoteResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AddNoteResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'note')  DocumentNote note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddNoteResponse() when $default != null:
return $default(_that.publicId,_that.openNotesForAgent,_that.openNotesForOperator,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'note')  DocumentNote note)  $default,) {final _that = this;
switch (_that) {
case _AddNoteResponse():
return $default(_that.publicId,_that.openNotesForAgent,_that.openNotesForOperator,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'note')  DocumentNote note)?  $default,) {final _that = this;
switch (_that) {
case _AddNoteResponse() when $default != null:
return $default(_that.publicId,_that.openNotesForAgent,_that.openNotesForOperator,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AddNoteResponse implements AddNoteResponse {
  const _AddNoteResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'open_notes_for_agent') required this.openNotesForAgent, @JsonKey(name: 'open_notes_for_operator') required this.openNotesForOperator, @JsonKey(name: 'note') required this.note});
  factory _AddNoteResponse.fromJson(Map<String, dynamic> json) => _$AddNoteResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'open_notes_for_agent') final  int openNotesForAgent;
@override@JsonKey(name: 'open_notes_for_operator') final  int openNotesForOperator;
@override@JsonKey(name: 'note') final  DocumentNote note;

/// Create a copy of AddNoteResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddNoteResponseCopyWith<_AddNoteResponse> get copyWith => __$AddNoteResponseCopyWithImpl<_AddNoteResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddNoteResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddNoteResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,openNotesForAgent,openNotesForOperator,note);

@override
String toString() {
  return 'AddNoteResponse(publicId: $publicId, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, note: $note)';
}


}

/// @nodoc
abstract mixin class _$AddNoteResponseCopyWith<$Res> implements $AddNoteResponseCopyWith<$Res> {
  factory _$AddNoteResponseCopyWith(_AddNoteResponse value, $Res Function(_AddNoteResponse) _then) = __$AddNoteResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'note') DocumentNote note
});


@override $DocumentNoteCopyWith<$Res> get note;

}
/// @nodoc
class __$AddNoteResponseCopyWithImpl<$Res>
    implements _$AddNoteResponseCopyWith<$Res> {
  __$AddNoteResponseCopyWithImpl(this._self, this._then);

  final _AddNoteResponse _self;
  final $Res Function(_AddNoteResponse) _then;

/// Create a copy of AddNoteResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? note = null,}) {
  return _then(_AddNoteResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as DocumentNote,
  ));
}

/// Create a copy of AddNoteResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DocumentNoteCopyWith<$Res> get note {
  
  return $DocumentNoteCopyWith<$Res>(_self.note, (value) {
    return _then(_self.copyWith(note: value));
  });
}
}


/// @nodoc
mixin _$DocumentNote {

@JsonKey(name: 'id') String get id;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'via') String get via;@JsonKey(name: 'author_kind') String get authorKind;@JsonKey(name: 'version') int get version;@JsonKey(name: 'body') String get body;@JsonKey(name: 'author_id') String? get authorId;@JsonKey(name: 'author_name') String? get authorName;@JsonKey(name: 'author_client_id') String? get authorClientId;@JsonKey(name: 'data') dynamic get data;@JsonKey(name: 'resolves') String? get resolves;@JsonKey(name: 'resolved_at') DateTime? get resolvedAt;@JsonKey(name: 'resolved_by') String? get resolvedBy;
/// Create a copy of DocumentNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentNoteCopyWith<DocumentNote> get copyWith => _$DocumentNoteCopyWithImpl<DocumentNote>(this as DocumentNote, _$identity);

  /// Serializes this DocumentNote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentNote&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.via, via) || other.via == via)&&(identical(other.authorKind, authorKind) || other.authorKind == authorKind)&&(identical(other.version, version) || other.version == version)&&(identical(other.body, body) || other.body == body)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.authorClientId, authorClientId) || other.authorClientId == authorClientId)&&const DeepCollectionEquality().equals(other.data, data)&&(identical(other.resolves, resolves) || other.resolves == resolves)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.resolvedBy, resolvedBy) || other.resolvedBy == resolvedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,createdAt,via,authorKind,version,body,authorId,authorName,authorClientId,const DeepCollectionEquality().hash(data),resolves,resolvedAt,resolvedBy);

@override
String toString() {
  return 'DocumentNote(id: $id, createdAt: $createdAt, via: $via, authorKind: $authorKind, version: $version, body: $body, authorId: $authorId, authorName: $authorName, authorClientId: $authorClientId, data: $data, resolves: $resolves, resolvedAt: $resolvedAt, resolvedBy: $resolvedBy)';
}


}

/// @nodoc
abstract mixin class $DocumentNoteCopyWith<$Res>  {
  factory $DocumentNoteCopyWith(DocumentNote value, $Res Function(DocumentNote) _then) = _$DocumentNoteCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'via') String via,@JsonKey(name: 'author_kind') String authorKind,@JsonKey(name: 'version') int version,@JsonKey(name: 'body') String body,@JsonKey(name: 'author_id') String? authorId,@JsonKey(name: 'author_name') String? authorName,@JsonKey(name: 'author_client_id') String? authorClientId,@JsonKey(name: 'data') dynamic data,@JsonKey(name: 'resolves') String? resolves,@JsonKey(name: 'resolved_at') DateTime? resolvedAt,@JsonKey(name: 'resolved_by') String? resolvedBy
});




}
/// @nodoc
class _$DocumentNoteCopyWithImpl<$Res>
    implements $DocumentNoteCopyWith<$Res> {
  _$DocumentNoteCopyWithImpl(this._self, this._then);

  final DocumentNote _self;
  final $Res Function(DocumentNote) _then;

/// Create a copy of DocumentNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = null,Object? via = null,Object? authorKind = null,Object? version = null,Object? body = null,Object? authorId = freezed,Object? authorName = freezed,Object? authorClientId = freezed,Object? data = freezed,Object? resolves = freezed,Object? resolvedAt = freezed,Object? resolvedBy = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,via: null == via ? _self.via : via // ignore: cast_nullable_to_non_nullable
as String,authorKind: null == authorKind ? _self.authorKind : authorKind // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,authorId: freezed == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String?,authorName: freezed == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String?,authorClientId: freezed == authorClientId ? _self.authorClientId : authorClientId // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as dynamic,resolves: freezed == resolves ? _self.resolves : resolves // ignore: cast_nullable_to_non_nullable
as String?,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,resolvedBy: freezed == resolvedBy ? _self.resolvedBy : resolvedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentNote].
extension DocumentNotePatterns on DocumentNote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentNote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentNote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentNote value)  $default,){
final _that = this;
switch (_that) {
case _DocumentNote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentNote value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentNote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'via')  String via, @JsonKey(name: 'author_kind')  String authorKind, @JsonKey(name: 'version')  int version, @JsonKey(name: 'body')  String body, @JsonKey(name: 'author_id')  String? authorId, @JsonKey(name: 'author_name')  String? authorName, @JsonKey(name: 'author_client_id')  String? authorClientId, @JsonKey(name: 'data')  dynamic data, @JsonKey(name: 'resolves')  String? resolves, @JsonKey(name: 'resolved_at')  DateTime? resolvedAt, @JsonKey(name: 'resolved_by')  String? resolvedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentNote() when $default != null:
return $default(_that.id,_that.createdAt,_that.via,_that.authorKind,_that.version,_that.body,_that.authorId,_that.authorName,_that.authorClientId,_that.data,_that.resolves,_that.resolvedAt,_that.resolvedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'via')  String via, @JsonKey(name: 'author_kind')  String authorKind, @JsonKey(name: 'version')  int version, @JsonKey(name: 'body')  String body, @JsonKey(name: 'author_id')  String? authorId, @JsonKey(name: 'author_name')  String? authorName, @JsonKey(name: 'author_client_id')  String? authorClientId, @JsonKey(name: 'data')  dynamic data, @JsonKey(name: 'resolves')  String? resolves, @JsonKey(name: 'resolved_at')  DateTime? resolvedAt, @JsonKey(name: 'resolved_by')  String? resolvedBy)  $default,) {final _that = this;
switch (_that) {
case _DocumentNote():
return $default(_that.id,_that.createdAt,_that.via,_that.authorKind,_that.version,_that.body,_that.authorId,_that.authorName,_that.authorClientId,_that.data,_that.resolves,_that.resolvedAt,_that.resolvedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'via')  String via, @JsonKey(name: 'author_kind')  String authorKind, @JsonKey(name: 'version')  int version, @JsonKey(name: 'body')  String body, @JsonKey(name: 'author_id')  String? authorId, @JsonKey(name: 'author_name')  String? authorName, @JsonKey(name: 'author_client_id')  String? authorClientId, @JsonKey(name: 'data')  dynamic data, @JsonKey(name: 'resolves')  String? resolves, @JsonKey(name: 'resolved_at')  DateTime? resolvedAt, @JsonKey(name: 'resolved_by')  String? resolvedBy)?  $default,) {final _that = this;
switch (_that) {
case _DocumentNote() when $default != null:
return $default(_that.id,_that.createdAt,_that.via,_that.authorKind,_that.version,_that.body,_that.authorId,_that.authorName,_that.authorClientId,_that.data,_that.resolves,_that.resolvedAt,_that.resolvedBy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DocumentNote implements DocumentNote {
  const _DocumentNote({@JsonKey(name: 'id') required this.id, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'via') required this.via, @JsonKey(name: 'author_kind') required this.authorKind, @JsonKey(name: 'version') required this.version, @JsonKey(name: 'body') required this.body, @JsonKey(name: 'author_id') this.authorId, @JsonKey(name: 'author_name') this.authorName, @JsonKey(name: 'author_client_id') this.authorClientId, @JsonKey(name: 'data') this.data, @JsonKey(name: 'resolves') this.resolves, @JsonKey(name: 'resolved_at') this.resolvedAt, @JsonKey(name: 'resolved_by') this.resolvedBy});
  factory _DocumentNote.fromJson(Map<String, dynamic> json) => _$DocumentNoteFromJson(json);

@override@JsonKey(name: 'id') final  String id;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'via') final  String via;
@override@JsonKey(name: 'author_kind') final  String authorKind;
@override@JsonKey(name: 'version') final  int version;
@override@JsonKey(name: 'body') final  String body;
@override@JsonKey(name: 'author_id') final  String? authorId;
@override@JsonKey(name: 'author_name') final  String? authorName;
@override@JsonKey(name: 'author_client_id') final  String? authorClientId;
@override@JsonKey(name: 'data') final  dynamic data;
@override@JsonKey(name: 'resolves') final  String? resolves;
@override@JsonKey(name: 'resolved_at') final  DateTime? resolvedAt;
@override@JsonKey(name: 'resolved_by') final  String? resolvedBy;

/// Create a copy of DocumentNote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentNoteCopyWith<_DocumentNote> get copyWith => __$DocumentNoteCopyWithImpl<_DocumentNote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DocumentNoteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentNote&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.via, via) || other.via == via)&&(identical(other.authorKind, authorKind) || other.authorKind == authorKind)&&(identical(other.version, version) || other.version == version)&&(identical(other.body, body) || other.body == body)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.authorClientId, authorClientId) || other.authorClientId == authorClientId)&&const DeepCollectionEquality().equals(other.data, data)&&(identical(other.resolves, resolves) || other.resolves == resolves)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.resolvedBy, resolvedBy) || other.resolvedBy == resolvedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,createdAt,via,authorKind,version,body,authorId,authorName,authorClientId,const DeepCollectionEquality().hash(data),resolves,resolvedAt,resolvedBy);

@override
String toString() {
  return 'DocumentNote(id: $id, createdAt: $createdAt, via: $via, authorKind: $authorKind, version: $version, body: $body, authorId: $authorId, authorName: $authorName, authorClientId: $authorClientId, data: $data, resolves: $resolves, resolvedAt: $resolvedAt, resolvedBy: $resolvedBy)';
}


}

/// @nodoc
abstract mixin class _$DocumentNoteCopyWith<$Res> implements $DocumentNoteCopyWith<$Res> {
  factory _$DocumentNoteCopyWith(_DocumentNote value, $Res Function(_DocumentNote) _then) = __$DocumentNoteCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'via') String via,@JsonKey(name: 'author_kind') String authorKind,@JsonKey(name: 'version') int version,@JsonKey(name: 'body') String body,@JsonKey(name: 'author_id') String? authorId,@JsonKey(name: 'author_name') String? authorName,@JsonKey(name: 'author_client_id') String? authorClientId,@JsonKey(name: 'data') dynamic data,@JsonKey(name: 'resolves') String? resolves,@JsonKey(name: 'resolved_at') DateTime? resolvedAt,@JsonKey(name: 'resolved_by') String? resolvedBy
});




}
/// @nodoc
class __$DocumentNoteCopyWithImpl<$Res>
    implements _$DocumentNoteCopyWith<$Res> {
  __$DocumentNoteCopyWithImpl(this._self, this._then);

  final _DocumentNote _self;
  final $Res Function(_DocumentNote) _then;

/// Create a copy of DocumentNote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? createdAt = null,Object? via = null,Object? authorKind = null,Object? version = null,Object? body = null,Object? authorId = freezed,Object? authorName = freezed,Object? authorClientId = freezed,Object? data = freezed,Object? resolves = freezed,Object? resolvedAt = freezed,Object? resolvedBy = freezed,}) {
  return _then(_DocumentNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,via: null == via ? _self.via : via // ignore: cast_nullable_to_non_nullable
as String,authorKind: null == authorKind ? _self.authorKind : authorKind // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,authorId: freezed == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String?,authorName: freezed == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String?,authorClientId: freezed == authorClientId ? _self.authorClientId : authorClientId // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as dynamic,resolves: freezed == resolves ? _self.resolves : resolves // ignore: cast_nullable_to_non_nullable
as String?,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,resolvedBy: freezed == resolvedBy ? _self.resolvedBy : resolvedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AppleAppSiteAssociationResponse {

@JsonKey(name: 'applinks') AppleAppSiteAssociationResponseApplinks get applinks;
/// Create a copy of AppleAppSiteAssociationResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppleAppSiteAssociationResponseCopyWith<AppleAppSiteAssociationResponse> get copyWith => _$AppleAppSiteAssociationResponseCopyWithImpl<AppleAppSiteAssociationResponse>(this as AppleAppSiteAssociationResponse, _$identity);

  /// Serializes this AppleAppSiteAssociationResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppleAppSiteAssociationResponse&&(identical(other.applinks, applinks) || other.applinks == applinks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,applinks);

@override
String toString() {
  return 'AppleAppSiteAssociationResponse(applinks: $applinks)';
}


}

/// @nodoc
abstract mixin class $AppleAppSiteAssociationResponseCopyWith<$Res>  {
  factory $AppleAppSiteAssociationResponseCopyWith(AppleAppSiteAssociationResponse value, $Res Function(AppleAppSiteAssociationResponse) _then) = _$AppleAppSiteAssociationResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'applinks') AppleAppSiteAssociationResponseApplinks applinks
});


$AppleAppSiteAssociationResponseApplinksCopyWith<$Res> get applinks;

}
/// @nodoc
class _$AppleAppSiteAssociationResponseCopyWithImpl<$Res>
    implements $AppleAppSiteAssociationResponseCopyWith<$Res> {
  _$AppleAppSiteAssociationResponseCopyWithImpl(this._self, this._then);

  final AppleAppSiteAssociationResponse _self;
  final $Res Function(AppleAppSiteAssociationResponse) _then;

/// Create a copy of AppleAppSiteAssociationResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? applinks = null,}) {
  return _then(_self.copyWith(
applinks: null == applinks ? _self.applinks : applinks // ignore: cast_nullable_to_non_nullable
as AppleAppSiteAssociationResponseApplinks,
  ));
}
/// Create a copy of AppleAppSiteAssociationResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppleAppSiteAssociationResponseApplinksCopyWith<$Res> get applinks {
  
  return $AppleAppSiteAssociationResponseApplinksCopyWith<$Res>(_self.applinks, (value) {
    return _then(_self.copyWith(applinks: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppleAppSiteAssociationResponse].
extension AppleAppSiteAssociationResponsePatterns on AppleAppSiteAssociationResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppleAppSiteAssociationResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppleAppSiteAssociationResponse value)  $default,){
final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppleAppSiteAssociationResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'applinks')  AppleAppSiteAssociationResponseApplinks applinks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponse() when $default != null:
return $default(_that.applinks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'applinks')  AppleAppSiteAssociationResponseApplinks applinks)  $default,) {final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponse():
return $default(_that.applinks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'applinks')  AppleAppSiteAssociationResponseApplinks applinks)?  $default,) {final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponse() when $default != null:
return $default(_that.applinks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppleAppSiteAssociationResponse implements AppleAppSiteAssociationResponse {
  const _AppleAppSiteAssociationResponse({@JsonKey(name: 'applinks') required this.applinks});
  factory _AppleAppSiteAssociationResponse.fromJson(Map<String, dynamic> json) => _$AppleAppSiteAssociationResponseFromJson(json);

@override@JsonKey(name: 'applinks') final  AppleAppSiteAssociationResponseApplinks applinks;

/// Create a copy of AppleAppSiteAssociationResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppleAppSiteAssociationResponseCopyWith<_AppleAppSiteAssociationResponse> get copyWith => __$AppleAppSiteAssociationResponseCopyWithImpl<_AppleAppSiteAssociationResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppleAppSiteAssociationResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppleAppSiteAssociationResponse&&(identical(other.applinks, applinks) || other.applinks == applinks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,applinks);

@override
String toString() {
  return 'AppleAppSiteAssociationResponse(applinks: $applinks)';
}


}

/// @nodoc
abstract mixin class _$AppleAppSiteAssociationResponseCopyWith<$Res> implements $AppleAppSiteAssociationResponseCopyWith<$Res> {
  factory _$AppleAppSiteAssociationResponseCopyWith(_AppleAppSiteAssociationResponse value, $Res Function(_AppleAppSiteAssociationResponse) _then) = __$AppleAppSiteAssociationResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'applinks') AppleAppSiteAssociationResponseApplinks applinks
});


@override $AppleAppSiteAssociationResponseApplinksCopyWith<$Res> get applinks;

}
/// @nodoc
class __$AppleAppSiteAssociationResponseCopyWithImpl<$Res>
    implements _$AppleAppSiteAssociationResponseCopyWith<$Res> {
  __$AppleAppSiteAssociationResponseCopyWithImpl(this._self, this._then);

  final _AppleAppSiteAssociationResponse _self;
  final $Res Function(_AppleAppSiteAssociationResponse) _then;

/// Create a copy of AppleAppSiteAssociationResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? applinks = null,}) {
  return _then(_AppleAppSiteAssociationResponse(
applinks: null == applinks ? _self.applinks : applinks // ignore: cast_nullable_to_non_nullable
as AppleAppSiteAssociationResponseApplinks,
  ));
}

/// Create a copy of AppleAppSiteAssociationResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppleAppSiteAssociationResponseApplinksCopyWith<$Res> get applinks {
  
  return $AppleAppSiteAssociationResponseApplinksCopyWith<$Res>(_self.applinks, (value) {
    return _then(_self.copyWith(applinks: value));
  });
}
}


/// @nodoc
mixin _$AppleAppSiteAssociationResponseApplinks {

@JsonKey(name: 'apps') List<String> get apps;@JsonKey(name: 'components') List<AppleAppSiteAssociationResponseApplinksComponents> get components;
/// Create a copy of AppleAppSiteAssociationResponseApplinks
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppleAppSiteAssociationResponseApplinksCopyWith<AppleAppSiteAssociationResponseApplinks> get copyWith => _$AppleAppSiteAssociationResponseApplinksCopyWithImpl<AppleAppSiteAssociationResponseApplinks>(this as AppleAppSiteAssociationResponseApplinks, _$identity);

  /// Serializes this AppleAppSiteAssociationResponseApplinks to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppleAppSiteAssociationResponseApplinks&&const DeepCollectionEquality().equals(other.apps, apps)&&const DeepCollectionEquality().equals(other.components, components));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(apps),const DeepCollectionEquality().hash(components));

@override
String toString() {
  return 'AppleAppSiteAssociationResponseApplinks(apps: $apps, components: $components)';
}


}

/// @nodoc
abstract mixin class $AppleAppSiteAssociationResponseApplinksCopyWith<$Res>  {
  factory $AppleAppSiteAssociationResponseApplinksCopyWith(AppleAppSiteAssociationResponseApplinks value, $Res Function(AppleAppSiteAssociationResponseApplinks) _then) = _$AppleAppSiteAssociationResponseApplinksCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'apps') List<String> apps,@JsonKey(name: 'components') List<AppleAppSiteAssociationResponseApplinksComponents> components
});




}
/// @nodoc
class _$AppleAppSiteAssociationResponseApplinksCopyWithImpl<$Res>
    implements $AppleAppSiteAssociationResponseApplinksCopyWith<$Res> {
  _$AppleAppSiteAssociationResponseApplinksCopyWithImpl(this._self, this._then);

  final AppleAppSiteAssociationResponseApplinks _self;
  final $Res Function(AppleAppSiteAssociationResponseApplinks) _then;

/// Create a copy of AppleAppSiteAssociationResponseApplinks
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? apps = null,Object? components = null,}) {
  return _then(_self.copyWith(
apps: null == apps ? _self.apps : apps // ignore: cast_nullable_to_non_nullable
as List<String>,components: null == components ? _self.components : components // ignore: cast_nullable_to_non_nullable
as List<AppleAppSiteAssociationResponseApplinksComponents>,
  ));
}

}


/// Adds pattern-matching-related methods to [AppleAppSiteAssociationResponseApplinks].
extension AppleAppSiteAssociationResponseApplinksPatterns on AppleAppSiteAssociationResponseApplinks {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppleAppSiteAssociationResponseApplinks value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponseApplinks() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppleAppSiteAssociationResponseApplinks value)  $default,){
final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponseApplinks():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppleAppSiteAssociationResponseApplinks value)?  $default,){
final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponseApplinks() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'apps')  List<String> apps, @JsonKey(name: 'components')  List<AppleAppSiteAssociationResponseApplinksComponents> components)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponseApplinks() when $default != null:
return $default(_that.apps,_that.components);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'apps')  List<String> apps, @JsonKey(name: 'components')  List<AppleAppSiteAssociationResponseApplinksComponents> components)  $default,) {final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponseApplinks():
return $default(_that.apps,_that.components);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'apps')  List<String> apps, @JsonKey(name: 'components')  List<AppleAppSiteAssociationResponseApplinksComponents> components)?  $default,) {final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponseApplinks() when $default != null:
return $default(_that.apps,_that.components);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppleAppSiteAssociationResponseApplinks implements AppleAppSiteAssociationResponseApplinks {
  const _AppleAppSiteAssociationResponseApplinks({@JsonKey(name: 'apps') required final  List<String> apps, @JsonKey(name: 'components') required final  List<AppleAppSiteAssociationResponseApplinksComponents> components}): _apps = apps,_components = components;
  factory _AppleAppSiteAssociationResponseApplinks.fromJson(Map<String, dynamic> json) => _$AppleAppSiteAssociationResponseApplinksFromJson(json);

 final  List<String> _apps;
@override@JsonKey(name: 'apps') List<String> get apps {
  if (_apps is EqualUnmodifiableListView) return _apps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_apps);
}

 final  List<AppleAppSiteAssociationResponseApplinksComponents> _components;
@override@JsonKey(name: 'components') List<AppleAppSiteAssociationResponseApplinksComponents> get components {
  if (_components is EqualUnmodifiableListView) return _components;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_components);
}


/// Create a copy of AppleAppSiteAssociationResponseApplinks
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppleAppSiteAssociationResponseApplinksCopyWith<_AppleAppSiteAssociationResponseApplinks> get copyWith => __$AppleAppSiteAssociationResponseApplinksCopyWithImpl<_AppleAppSiteAssociationResponseApplinks>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppleAppSiteAssociationResponseApplinksToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppleAppSiteAssociationResponseApplinks&&const DeepCollectionEquality().equals(other._apps, _apps)&&const DeepCollectionEquality().equals(other._components, _components));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_apps),const DeepCollectionEquality().hash(_components));

@override
String toString() {
  return 'AppleAppSiteAssociationResponseApplinks(apps: $apps, components: $components)';
}


}

/// @nodoc
abstract mixin class _$AppleAppSiteAssociationResponseApplinksCopyWith<$Res> implements $AppleAppSiteAssociationResponseApplinksCopyWith<$Res> {
  factory _$AppleAppSiteAssociationResponseApplinksCopyWith(_AppleAppSiteAssociationResponseApplinks value, $Res Function(_AppleAppSiteAssociationResponseApplinks) _then) = __$AppleAppSiteAssociationResponseApplinksCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'apps') List<String> apps,@JsonKey(name: 'components') List<AppleAppSiteAssociationResponseApplinksComponents> components
});




}
/// @nodoc
class __$AppleAppSiteAssociationResponseApplinksCopyWithImpl<$Res>
    implements _$AppleAppSiteAssociationResponseApplinksCopyWith<$Res> {
  __$AppleAppSiteAssociationResponseApplinksCopyWithImpl(this._self, this._then);

  final _AppleAppSiteAssociationResponseApplinks _self;
  final $Res Function(_AppleAppSiteAssociationResponseApplinks) _then;

/// Create a copy of AppleAppSiteAssociationResponseApplinks
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? apps = null,Object? components = null,}) {
  return _then(_AppleAppSiteAssociationResponseApplinks(
apps: null == apps ? _self._apps : apps // ignore: cast_nullable_to_non_nullable
as List<String>,components: null == components ? _self._components : components // ignore: cast_nullable_to_non_nullable
as List<AppleAppSiteAssociationResponseApplinksComponents>,
  ));
}


}


/// @nodoc
mixin _$AppleAppSiteAssociationResponseApplinksComponents {

@JsonKey(name: 'appID') String get appID;@JsonKey(name: 'paths') List<String> get paths;
/// Create a copy of AppleAppSiteAssociationResponseApplinksComponents
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppleAppSiteAssociationResponseApplinksComponentsCopyWith<AppleAppSiteAssociationResponseApplinksComponents> get copyWith => _$AppleAppSiteAssociationResponseApplinksComponentsCopyWithImpl<AppleAppSiteAssociationResponseApplinksComponents>(this as AppleAppSiteAssociationResponseApplinksComponents, _$identity);

  /// Serializes this AppleAppSiteAssociationResponseApplinksComponents to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppleAppSiteAssociationResponseApplinksComponents&&(identical(other.appID, appID) || other.appID == appID)&&const DeepCollectionEquality().equals(other.paths, paths));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,appID,const DeepCollectionEquality().hash(paths));

@override
String toString() {
  return 'AppleAppSiteAssociationResponseApplinksComponents(appID: $appID, paths: $paths)';
}


}

/// @nodoc
abstract mixin class $AppleAppSiteAssociationResponseApplinksComponentsCopyWith<$Res>  {
  factory $AppleAppSiteAssociationResponseApplinksComponentsCopyWith(AppleAppSiteAssociationResponseApplinksComponents value, $Res Function(AppleAppSiteAssociationResponseApplinksComponents) _then) = _$AppleAppSiteAssociationResponseApplinksComponentsCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'appID') String appID,@JsonKey(name: 'paths') List<String> paths
});




}
/// @nodoc
class _$AppleAppSiteAssociationResponseApplinksComponentsCopyWithImpl<$Res>
    implements $AppleAppSiteAssociationResponseApplinksComponentsCopyWith<$Res> {
  _$AppleAppSiteAssociationResponseApplinksComponentsCopyWithImpl(this._self, this._then);

  final AppleAppSiteAssociationResponseApplinksComponents _self;
  final $Res Function(AppleAppSiteAssociationResponseApplinksComponents) _then;

/// Create a copy of AppleAppSiteAssociationResponseApplinksComponents
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appID = null,Object? paths = null,}) {
  return _then(_self.copyWith(
appID: null == appID ? _self.appID : appID // ignore: cast_nullable_to_non_nullable
as String,paths: null == paths ? _self.paths : paths // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AppleAppSiteAssociationResponseApplinksComponents].
extension AppleAppSiteAssociationResponseApplinksComponentsPatterns on AppleAppSiteAssociationResponseApplinksComponents {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppleAppSiteAssociationResponseApplinksComponents value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponseApplinksComponents() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppleAppSiteAssociationResponseApplinksComponents value)  $default,){
final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponseApplinksComponents():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppleAppSiteAssociationResponseApplinksComponents value)?  $default,){
final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponseApplinksComponents() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'appID')  String appID, @JsonKey(name: 'paths')  List<String> paths)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponseApplinksComponents() when $default != null:
return $default(_that.appID,_that.paths);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'appID')  String appID, @JsonKey(name: 'paths')  List<String> paths)  $default,) {final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponseApplinksComponents():
return $default(_that.appID,_that.paths);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'appID')  String appID, @JsonKey(name: 'paths')  List<String> paths)?  $default,) {final _that = this;
switch (_that) {
case _AppleAppSiteAssociationResponseApplinksComponents() when $default != null:
return $default(_that.appID,_that.paths);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppleAppSiteAssociationResponseApplinksComponents implements AppleAppSiteAssociationResponseApplinksComponents {
  const _AppleAppSiteAssociationResponseApplinksComponents({@JsonKey(name: 'appID') required this.appID, @JsonKey(name: 'paths') required final  List<String> paths}): _paths = paths;
  factory _AppleAppSiteAssociationResponseApplinksComponents.fromJson(Map<String, dynamic> json) => _$AppleAppSiteAssociationResponseApplinksComponentsFromJson(json);

@override@JsonKey(name: 'appID') final  String appID;
 final  List<String> _paths;
@override@JsonKey(name: 'paths') List<String> get paths {
  if (_paths is EqualUnmodifiableListView) return _paths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_paths);
}


/// Create a copy of AppleAppSiteAssociationResponseApplinksComponents
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppleAppSiteAssociationResponseApplinksComponentsCopyWith<_AppleAppSiteAssociationResponseApplinksComponents> get copyWith => __$AppleAppSiteAssociationResponseApplinksComponentsCopyWithImpl<_AppleAppSiteAssociationResponseApplinksComponents>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppleAppSiteAssociationResponseApplinksComponentsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppleAppSiteAssociationResponseApplinksComponents&&(identical(other.appID, appID) || other.appID == appID)&&const DeepCollectionEquality().equals(other._paths, _paths));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,appID,const DeepCollectionEquality().hash(_paths));

@override
String toString() {
  return 'AppleAppSiteAssociationResponseApplinksComponents(appID: $appID, paths: $paths)';
}


}

/// @nodoc
abstract mixin class _$AppleAppSiteAssociationResponseApplinksComponentsCopyWith<$Res> implements $AppleAppSiteAssociationResponseApplinksComponentsCopyWith<$Res> {
  factory _$AppleAppSiteAssociationResponseApplinksComponentsCopyWith(_AppleAppSiteAssociationResponseApplinksComponents value, $Res Function(_AppleAppSiteAssociationResponseApplinksComponents) _then) = __$AppleAppSiteAssociationResponseApplinksComponentsCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'appID') String appID,@JsonKey(name: 'paths') List<String> paths
});




}
/// @nodoc
class __$AppleAppSiteAssociationResponseApplinksComponentsCopyWithImpl<$Res>
    implements _$AppleAppSiteAssociationResponseApplinksComponentsCopyWith<$Res> {
  __$AppleAppSiteAssociationResponseApplinksComponentsCopyWithImpl(this._self, this._then);

  final _AppleAppSiteAssociationResponseApplinksComponents _self;
  final $Res Function(_AppleAppSiteAssociationResponseApplinksComponents) _then;

/// Create a copy of AppleAppSiteAssociationResponseApplinksComponents
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appID = null,Object? paths = null,}) {
  return _then(_AppleAppSiteAssociationResponseApplinksComponents(
appID: null == appID ? _self.appID : appID // ignore: cast_nullable_to_non_nullable
as String,paths: null == paths ? _self._paths : paths // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$AuditEvent {

@JsonKey(name: 'id') String get id;@JsonKey(name: 'at') String get at;@JsonKey(name: 'kind') String get kind;@JsonKey(name: 'principal_kind') String get principalKind;@JsonKey(name: 'outcome') String get outcome;@JsonKey(name: 'agent_id') String? get agentId;@JsonKey(name: 'client_id') String? get clientId;@JsonKey(name: 'key_id') String? get keyId;@JsonKey(name: 'document_id') String? get documentId;@JsonKey(name: 'detail') dynamic get detail;@JsonKey(name: 'request_id') String? get requestId;
/// Create a copy of AuditEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditEventCopyWith<AuditEvent> get copyWith => _$AuditEventCopyWithImpl<AuditEvent>(this as AuditEvent, _$identity);

  /// Serializes this AuditEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.at, at) || other.at == at)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.principalKind, principalKind) || other.principalKind == principalKind)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.keyId, keyId) || other.keyId == keyId)&&(identical(other.documentId, documentId) || other.documentId == documentId)&&const DeepCollectionEquality().equals(other.detail, detail)&&(identical(other.requestId, requestId) || other.requestId == requestId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,at,kind,principalKind,outcome,agentId,clientId,keyId,documentId,const DeepCollectionEquality().hash(detail),requestId);

@override
String toString() {
  return 'AuditEvent(id: $id, at: $at, kind: $kind, principalKind: $principalKind, outcome: $outcome, agentId: $agentId, clientId: $clientId, keyId: $keyId, documentId: $documentId, detail: $detail, requestId: $requestId)';
}


}

/// @nodoc
abstract mixin class $AuditEventCopyWith<$Res>  {
  factory $AuditEventCopyWith(AuditEvent value, $Res Function(AuditEvent) _then) = _$AuditEventCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'at') String at,@JsonKey(name: 'kind') String kind,@JsonKey(name: 'principal_kind') String principalKind,@JsonKey(name: 'outcome') String outcome,@JsonKey(name: 'agent_id') String? agentId,@JsonKey(name: 'client_id') String? clientId,@JsonKey(name: 'key_id') String? keyId,@JsonKey(name: 'document_id') String? documentId,@JsonKey(name: 'detail') dynamic detail,@JsonKey(name: 'request_id') String? requestId
});




}
/// @nodoc
class _$AuditEventCopyWithImpl<$Res>
    implements $AuditEventCopyWith<$Res> {
  _$AuditEventCopyWithImpl(this._self, this._then);

  final AuditEvent _self;
  final $Res Function(AuditEvent) _then;

/// Create a copy of AuditEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? at = null,Object? kind = null,Object? principalKind = null,Object? outcome = null,Object? agentId = freezed,Object? clientId = freezed,Object? keyId = freezed,Object? documentId = freezed,Object? detail = freezed,Object? requestId = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,principalKind: null == principalKind ? _self.principalKind : principalKind // ignore: cast_nullable_to_non_nullable
as String,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as String,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String?,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,keyId: freezed == keyId ? _self.keyId : keyId // ignore: cast_nullable_to_non_nullable
as String?,documentId: freezed == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as String?,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as dynamic,requestId: freezed == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AuditEvent].
extension AuditEventPatterns on AuditEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuditEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuditEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuditEvent value)  $default,){
final _that = this;
switch (_that) {
case _AuditEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuditEvent value)?  $default,){
final _that = this;
switch (_that) {
case _AuditEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'at')  String at, @JsonKey(name: 'kind')  String kind, @JsonKey(name: 'principal_kind')  String principalKind, @JsonKey(name: 'outcome')  String outcome, @JsonKey(name: 'agent_id')  String? agentId, @JsonKey(name: 'client_id')  String? clientId, @JsonKey(name: 'key_id')  String? keyId, @JsonKey(name: 'document_id')  String? documentId, @JsonKey(name: 'detail')  dynamic detail, @JsonKey(name: 'request_id')  String? requestId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditEvent() when $default != null:
return $default(_that.id,_that.at,_that.kind,_that.principalKind,_that.outcome,_that.agentId,_that.clientId,_that.keyId,_that.documentId,_that.detail,_that.requestId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'at')  String at, @JsonKey(name: 'kind')  String kind, @JsonKey(name: 'principal_kind')  String principalKind, @JsonKey(name: 'outcome')  String outcome, @JsonKey(name: 'agent_id')  String? agentId, @JsonKey(name: 'client_id')  String? clientId, @JsonKey(name: 'key_id')  String? keyId, @JsonKey(name: 'document_id')  String? documentId, @JsonKey(name: 'detail')  dynamic detail, @JsonKey(name: 'request_id')  String? requestId)  $default,) {final _that = this;
switch (_that) {
case _AuditEvent():
return $default(_that.id,_that.at,_that.kind,_that.principalKind,_that.outcome,_that.agentId,_that.clientId,_that.keyId,_that.documentId,_that.detail,_that.requestId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'at')  String at, @JsonKey(name: 'kind')  String kind, @JsonKey(name: 'principal_kind')  String principalKind, @JsonKey(name: 'outcome')  String outcome, @JsonKey(name: 'agent_id')  String? agentId, @JsonKey(name: 'client_id')  String? clientId, @JsonKey(name: 'key_id')  String? keyId, @JsonKey(name: 'document_id')  String? documentId, @JsonKey(name: 'detail')  dynamic detail, @JsonKey(name: 'request_id')  String? requestId)?  $default,) {final _that = this;
switch (_that) {
case _AuditEvent() when $default != null:
return $default(_that.id,_that.at,_that.kind,_that.principalKind,_that.outcome,_that.agentId,_that.clientId,_that.keyId,_that.documentId,_that.detail,_that.requestId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuditEvent implements AuditEvent {
  const _AuditEvent({@JsonKey(name: 'id') required this.id, @JsonKey(name: 'at') required this.at, @JsonKey(name: 'kind') required this.kind, @JsonKey(name: 'principal_kind') required this.principalKind, @JsonKey(name: 'outcome') required this.outcome, @JsonKey(name: 'agent_id') this.agentId, @JsonKey(name: 'client_id') this.clientId, @JsonKey(name: 'key_id') this.keyId, @JsonKey(name: 'document_id') this.documentId, @JsonKey(name: 'detail') this.detail, @JsonKey(name: 'request_id') this.requestId});
  factory _AuditEvent.fromJson(Map<String, dynamic> json) => _$AuditEventFromJson(json);

@override@JsonKey(name: 'id') final  String id;
@override@JsonKey(name: 'at') final  String at;
@override@JsonKey(name: 'kind') final  String kind;
@override@JsonKey(name: 'principal_kind') final  String principalKind;
@override@JsonKey(name: 'outcome') final  String outcome;
@override@JsonKey(name: 'agent_id') final  String? agentId;
@override@JsonKey(name: 'client_id') final  String? clientId;
@override@JsonKey(name: 'key_id') final  String? keyId;
@override@JsonKey(name: 'document_id') final  String? documentId;
@override@JsonKey(name: 'detail') final  dynamic detail;
@override@JsonKey(name: 'request_id') final  String? requestId;

/// Create a copy of AuditEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuditEventCopyWith<_AuditEvent> get copyWith => __$AuditEventCopyWithImpl<_AuditEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuditEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.at, at) || other.at == at)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.principalKind, principalKind) || other.principalKind == principalKind)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.keyId, keyId) || other.keyId == keyId)&&(identical(other.documentId, documentId) || other.documentId == documentId)&&const DeepCollectionEquality().equals(other.detail, detail)&&(identical(other.requestId, requestId) || other.requestId == requestId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,at,kind,principalKind,outcome,agentId,clientId,keyId,documentId,const DeepCollectionEquality().hash(detail),requestId);

@override
String toString() {
  return 'AuditEvent(id: $id, at: $at, kind: $kind, principalKind: $principalKind, outcome: $outcome, agentId: $agentId, clientId: $clientId, keyId: $keyId, documentId: $documentId, detail: $detail, requestId: $requestId)';
}


}

/// @nodoc
abstract mixin class _$AuditEventCopyWith<$Res> implements $AuditEventCopyWith<$Res> {
  factory _$AuditEventCopyWith(_AuditEvent value, $Res Function(_AuditEvent) _then) = __$AuditEventCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'at') String at,@JsonKey(name: 'kind') String kind,@JsonKey(name: 'principal_kind') String principalKind,@JsonKey(name: 'outcome') String outcome,@JsonKey(name: 'agent_id') String? agentId,@JsonKey(name: 'client_id') String? clientId,@JsonKey(name: 'key_id') String? keyId,@JsonKey(name: 'document_id') String? documentId,@JsonKey(name: 'detail') dynamic detail,@JsonKey(name: 'request_id') String? requestId
});




}
/// @nodoc
class __$AuditEventCopyWithImpl<$Res>
    implements _$AuditEventCopyWith<$Res> {
  __$AuditEventCopyWithImpl(this._self, this._then);

  final _AuditEvent _self;
  final $Res Function(_AuditEvent) _then;

/// Create a copy of AuditEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? at = null,Object? kind = null,Object? principalKind = null,Object? outcome = null,Object? agentId = freezed,Object? clientId = freezed,Object? keyId = freezed,Object? documentId = freezed,Object? detail = freezed,Object? requestId = freezed,}) {
  return _then(_AuditEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,principalKind: null == principalKind ? _self.principalKind : principalKind // ignore: cast_nullable_to_non_nullable
as String,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as String,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String?,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,keyId: freezed == keyId ? _self.keyId : keyId // ignore: cast_nullable_to_non_nullable
as String?,documentId: freezed == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as String?,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as dynamic,requestId: freezed == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$BackfillResponse {

@JsonKey(name: 'mode') String get mode;@JsonKey(name: 'scanned') int get scanned;@JsonKey(name: 'embedded') int get embedded;@JsonKey(name: 'vectors') int get vectors;@JsonKey(name: 'skipped') int get skipped;@JsonKey(name: 'next_cursor') String? get nextCursor;
/// Create a copy of BackfillResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackfillResponseCopyWith<BackfillResponse> get copyWith => _$BackfillResponseCopyWithImpl<BackfillResponse>(this as BackfillResponse, _$identity);

  /// Serializes this BackfillResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackfillResponse&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.scanned, scanned) || other.scanned == scanned)&&(identical(other.embedded, embedded) || other.embedded == embedded)&&(identical(other.vectors, vectors) || other.vectors == vectors)&&(identical(other.skipped, skipped) || other.skipped == skipped)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,scanned,embedded,vectors,skipped,nextCursor);

@override
String toString() {
  return 'BackfillResponse(mode: $mode, scanned: $scanned, embedded: $embedded, vectors: $vectors, skipped: $skipped, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $BackfillResponseCopyWith<$Res>  {
  factory $BackfillResponseCopyWith(BackfillResponse value, $Res Function(BackfillResponse) _then) = _$BackfillResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'mode') String mode,@JsonKey(name: 'scanned') int scanned,@JsonKey(name: 'embedded') int embedded,@JsonKey(name: 'vectors') int vectors,@JsonKey(name: 'skipped') int skipped,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class _$BackfillResponseCopyWithImpl<$Res>
    implements $BackfillResponseCopyWith<$Res> {
  _$BackfillResponseCopyWithImpl(this._self, this._then);

  final BackfillResponse _self;
  final $Res Function(BackfillResponse) _then;

/// Create a copy of BackfillResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? scanned = null,Object? embedded = null,Object? vectors = null,Object? skipped = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,scanned: null == scanned ? _self.scanned : scanned // ignore: cast_nullable_to_non_nullable
as int,embedded: null == embedded ? _self.embedded : embedded // ignore: cast_nullable_to_non_nullable
as int,vectors: null == vectors ? _self.vectors : vectors // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as int,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BackfillResponse].
extension BackfillResponsePatterns on BackfillResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackfillResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackfillResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackfillResponse value)  $default,){
final _that = this;
switch (_that) {
case _BackfillResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackfillResponse value)?  $default,){
final _that = this;
switch (_that) {
case _BackfillResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'scanned')  int scanned, @JsonKey(name: 'embedded')  int embedded, @JsonKey(name: 'vectors')  int vectors, @JsonKey(name: 'skipped')  int skipped, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackfillResponse() when $default != null:
return $default(_that.mode,_that.scanned,_that.embedded,_that.vectors,_that.skipped,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'scanned')  int scanned, @JsonKey(name: 'embedded')  int embedded, @JsonKey(name: 'vectors')  int vectors, @JsonKey(name: 'skipped')  int skipped, @JsonKey(name: 'next_cursor')  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _BackfillResponse():
return $default(_that.mode,_that.scanned,_that.embedded,_that.vectors,_that.skipped,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'scanned')  int scanned, @JsonKey(name: 'embedded')  int embedded, @JsonKey(name: 'vectors')  int vectors, @JsonKey(name: 'skipped')  int skipped, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _BackfillResponse() when $default != null:
return $default(_that.mode,_that.scanned,_that.embedded,_that.vectors,_that.skipped,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackfillResponse implements BackfillResponse {
  const _BackfillResponse({@JsonKey(name: 'mode') required this.mode, @JsonKey(name: 'scanned') required this.scanned, @JsonKey(name: 'embedded') required this.embedded, @JsonKey(name: 'vectors') required this.vectors, @JsonKey(name: 'skipped') required this.skipped, @JsonKey(name: 'next_cursor') this.nextCursor});
  factory _BackfillResponse.fromJson(Map<String, dynamic> json) => _$BackfillResponseFromJson(json);

@override@JsonKey(name: 'mode') final  String mode;
@override@JsonKey(name: 'scanned') final  int scanned;
@override@JsonKey(name: 'embedded') final  int embedded;
@override@JsonKey(name: 'vectors') final  int vectors;
@override@JsonKey(name: 'skipped') final  int skipped;
@override@JsonKey(name: 'next_cursor') final  String? nextCursor;

/// Create a copy of BackfillResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackfillResponseCopyWith<_BackfillResponse> get copyWith => __$BackfillResponseCopyWithImpl<_BackfillResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackfillResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackfillResponse&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.scanned, scanned) || other.scanned == scanned)&&(identical(other.embedded, embedded) || other.embedded == embedded)&&(identical(other.vectors, vectors) || other.vectors == vectors)&&(identical(other.skipped, skipped) || other.skipped == skipped)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,scanned,embedded,vectors,skipped,nextCursor);

@override
String toString() {
  return 'BackfillResponse(mode: $mode, scanned: $scanned, embedded: $embedded, vectors: $vectors, skipped: $skipped, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$BackfillResponseCopyWith<$Res> implements $BackfillResponseCopyWith<$Res> {
  factory _$BackfillResponseCopyWith(_BackfillResponse value, $Res Function(_BackfillResponse) _then) = __$BackfillResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'mode') String mode,@JsonKey(name: 'scanned') int scanned,@JsonKey(name: 'embedded') int embedded,@JsonKey(name: 'vectors') int vectors,@JsonKey(name: 'skipped') int skipped,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class __$BackfillResponseCopyWithImpl<$Res>
    implements _$BackfillResponseCopyWith<$Res> {
  __$BackfillResponseCopyWithImpl(this._self, this._then);

  final _BackfillResponse _self;
  final $Res Function(_BackfillResponse) _then;

/// Create a copy of BackfillResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? scanned = null,Object? embedded = null,Object? vectors = null,Object? skipped = null,Object? nextCursor = freezed,}) {
  return _then(_BackfillResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,scanned: null == scanned ? _self.scanned : scanned // ignore: cast_nullable_to_non_nullable
as int,embedded: null == embedded ? _self.embedded : embedded // ignore: cast_nullable_to_non_nullable
as int,vectors: null == vectors ? _self.vectors : vectors // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as int,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ClearSlugRedirectResponse {

@JsonKey(name: 'slug') String get slug;@JsonKey(name: 'redirect_to') dynamic get redirectTo;
/// Create a copy of ClearSlugRedirectResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClearSlugRedirectResponseCopyWith<ClearSlugRedirectResponse> get copyWith => _$ClearSlugRedirectResponseCopyWithImpl<ClearSlugRedirectResponse>(this as ClearSlugRedirectResponse, _$identity);

  /// Serializes this ClearSlugRedirectResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClearSlugRedirectResponse&&(identical(other.slug, slug) || other.slug == slug)&&const DeepCollectionEquality().equals(other.redirectTo, redirectTo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,slug,const DeepCollectionEquality().hash(redirectTo));

@override
String toString() {
  return 'ClearSlugRedirectResponse(slug: $slug, redirectTo: $redirectTo)';
}


}

/// @nodoc
abstract mixin class $ClearSlugRedirectResponseCopyWith<$Res>  {
  factory $ClearSlugRedirectResponseCopyWith(ClearSlugRedirectResponse value, $Res Function(ClearSlugRedirectResponse) _then) = _$ClearSlugRedirectResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'slug') String slug,@JsonKey(name: 'redirect_to') dynamic redirectTo
});




}
/// @nodoc
class _$ClearSlugRedirectResponseCopyWithImpl<$Res>
    implements $ClearSlugRedirectResponseCopyWith<$Res> {
  _$ClearSlugRedirectResponseCopyWithImpl(this._self, this._then);

  final ClearSlugRedirectResponse _self;
  final $Res Function(ClearSlugRedirectResponse) _then;

/// Create a copy of ClearSlugRedirectResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slug = null,Object? redirectTo = freezed,}) {
  return _then(_self.copyWith(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,redirectTo: freezed == redirectTo ? _self.redirectTo : redirectTo // ignore: cast_nullable_to_non_nullable
as dynamic,
  ));
}

}


/// Adds pattern-matching-related methods to [ClearSlugRedirectResponse].
extension ClearSlugRedirectResponsePatterns on ClearSlugRedirectResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClearSlugRedirectResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClearSlugRedirectResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClearSlugRedirectResponse value)  $default,){
final _that = this;
switch (_that) {
case _ClearSlugRedirectResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClearSlugRedirectResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ClearSlugRedirectResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'slug')  String slug, @JsonKey(name: 'redirect_to')  dynamic redirectTo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClearSlugRedirectResponse() when $default != null:
return $default(_that.slug,_that.redirectTo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'slug')  String slug, @JsonKey(name: 'redirect_to')  dynamic redirectTo)  $default,) {final _that = this;
switch (_that) {
case _ClearSlugRedirectResponse():
return $default(_that.slug,_that.redirectTo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'slug')  String slug, @JsonKey(name: 'redirect_to')  dynamic redirectTo)?  $default,) {final _that = this;
switch (_that) {
case _ClearSlugRedirectResponse() when $default != null:
return $default(_that.slug,_that.redirectTo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClearSlugRedirectResponse implements ClearSlugRedirectResponse {
  const _ClearSlugRedirectResponse({@JsonKey(name: 'slug') required this.slug, @JsonKey(name: 'redirect_to') this.redirectTo});
  factory _ClearSlugRedirectResponse.fromJson(Map<String, dynamic> json) => _$ClearSlugRedirectResponseFromJson(json);

@override@JsonKey(name: 'slug') final  String slug;
@override@JsonKey(name: 'redirect_to') final  dynamic redirectTo;

/// Create a copy of ClearSlugRedirectResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClearSlugRedirectResponseCopyWith<_ClearSlugRedirectResponse> get copyWith => __$ClearSlugRedirectResponseCopyWithImpl<_ClearSlugRedirectResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClearSlugRedirectResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClearSlugRedirectResponse&&(identical(other.slug, slug) || other.slug == slug)&&const DeepCollectionEquality().equals(other.redirectTo, redirectTo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,slug,const DeepCollectionEquality().hash(redirectTo));

@override
String toString() {
  return 'ClearSlugRedirectResponse(slug: $slug, redirectTo: $redirectTo)';
}


}

/// @nodoc
abstract mixin class _$ClearSlugRedirectResponseCopyWith<$Res> implements $ClearSlugRedirectResponseCopyWith<$Res> {
  factory _$ClearSlugRedirectResponseCopyWith(_ClearSlugRedirectResponse value, $Res Function(_ClearSlugRedirectResponse) _then) = __$ClearSlugRedirectResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'slug') String slug,@JsonKey(name: 'redirect_to') dynamic redirectTo
});




}
/// @nodoc
class __$ClearSlugRedirectResponseCopyWithImpl<$Res>
    implements _$ClearSlugRedirectResponseCopyWith<$Res> {
  __$ClearSlugRedirectResponseCopyWithImpl(this._self, this._then);

  final _ClearSlugRedirectResponse _self;
  final $Res Function(_ClearSlugRedirectResponse) _then;

/// Create a copy of ClearSlugRedirectResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slug = null,Object? redirectTo = freezed,}) {
  return _then(_ClearSlugRedirectResponse(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,redirectTo: freezed == redirectTo ? _self.redirectTo : redirectTo // ignore: cast_nullable_to_non_nullable
as dynamic,
  ));
}


}


/// @nodoc
mixin _$CreateOAuthClientResponse {

@JsonKey(name: 'client_id') String get clientId;@JsonKey(name: 'client_secret') String get clientSecret;@JsonKey(name: 'mcp_url') String get mcpUrl;@JsonKey(name: 'agent_id') String get agentId;@JsonKey(name: 'agent_name') String get agentName;@JsonKey(name: 'redirect_uris') List<String> get redirectUris;@JsonKey(name: 'note') String get note;
/// Create a copy of CreateOAuthClientResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateOAuthClientResponseCopyWith<CreateOAuthClientResponse> get copyWith => _$CreateOAuthClientResponseCopyWithImpl<CreateOAuthClientResponse>(this as CreateOAuthClientResponse, _$identity);

  /// Serializes this CreateOAuthClientResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateOAuthClientResponse&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientSecret, clientSecret) || other.clientSecret == clientSecret)&&(identical(other.mcpUrl, mcpUrl) || other.mcpUrl == mcpUrl)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.agentName, agentName) || other.agentName == agentName)&&const DeepCollectionEquality().equals(other.redirectUris, redirectUris)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientId,clientSecret,mcpUrl,agentId,agentName,const DeepCollectionEquality().hash(redirectUris),note);

@override
String toString() {
  return 'CreateOAuthClientResponse(clientId: $clientId, clientSecret: $clientSecret, mcpUrl: $mcpUrl, agentId: $agentId, agentName: $agentName, redirectUris: $redirectUris, note: $note)';
}


}

/// @nodoc
abstract mixin class $CreateOAuthClientResponseCopyWith<$Res>  {
  factory $CreateOAuthClientResponseCopyWith(CreateOAuthClientResponse value, $Res Function(CreateOAuthClientResponse) _then) = _$CreateOAuthClientResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'client_id') String clientId,@JsonKey(name: 'client_secret') String clientSecret,@JsonKey(name: 'mcp_url') String mcpUrl,@JsonKey(name: 'agent_id') String agentId,@JsonKey(name: 'agent_name') String agentName,@JsonKey(name: 'redirect_uris') List<String> redirectUris,@JsonKey(name: 'note') String note
});




}
/// @nodoc
class _$CreateOAuthClientResponseCopyWithImpl<$Res>
    implements $CreateOAuthClientResponseCopyWith<$Res> {
  _$CreateOAuthClientResponseCopyWithImpl(this._self, this._then);

  final CreateOAuthClientResponse _self;
  final $Res Function(CreateOAuthClientResponse) _then;

/// Create a copy of CreateOAuthClientResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientId = null,Object? clientSecret = null,Object? mcpUrl = null,Object? agentId = null,Object? agentName = null,Object? redirectUris = null,Object? note = null,}) {
  return _then(_self.copyWith(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,clientSecret: null == clientSecret ? _self.clientSecret : clientSecret // ignore: cast_nullable_to_non_nullable
as String,mcpUrl: null == mcpUrl ? _self.mcpUrl : mcpUrl // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,agentName: null == agentName ? _self.agentName : agentName // ignore: cast_nullable_to_non_nullable
as String,redirectUris: null == redirectUris ? _self.redirectUris : redirectUris // ignore: cast_nullable_to_non_nullable
as List<String>,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateOAuthClientResponse].
extension CreateOAuthClientResponsePatterns on CreateOAuthClientResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateOAuthClientResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateOAuthClientResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateOAuthClientResponse value)  $default,){
final _that = this;
switch (_that) {
case _CreateOAuthClientResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateOAuthClientResponse value)?  $default,){
final _that = this;
switch (_that) {
case _CreateOAuthClientResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'client_id')  String clientId, @JsonKey(name: 'client_secret')  String clientSecret, @JsonKey(name: 'mcp_url')  String mcpUrl, @JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'agent_name')  String agentName, @JsonKey(name: 'redirect_uris')  List<String> redirectUris, @JsonKey(name: 'note')  String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateOAuthClientResponse() when $default != null:
return $default(_that.clientId,_that.clientSecret,_that.mcpUrl,_that.agentId,_that.agentName,_that.redirectUris,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'client_id')  String clientId, @JsonKey(name: 'client_secret')  String clientSecret, @JsonKey(name: 'mcp_url')  String mcpUrl, @JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'agent_name')  String agentName, @JsonKey(name: 'redirect_uris')  List<String> redirectUris, @JsonKey(name: 'note')  String note)  $default,) {final _that = this;
switch (_that) {
case _CreateOAuthClientResponse():
return $default(_that.clientId,_that.clientSecret,_that.mcpUrl,_that.agentId,_that.agentName,_that.redirectUris,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'client_id')  String clientId, @JsonKey(name: 'client_secret')  String clientSecret, @JsonKey(name: 'mcp_url')  String mcpUrl, @JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'agent_name')  String agentName, @JsonKey(name: 'redirect_uris')  List<String> redirectUris, @JsonKey(name: 'note')  String note)?  $default,) {final _that = this;
switch (_that) {
case _CreateOAuthClientResponse() when $default != null:
return $default(_that.clientId,_that.clientSecret,_that.mcpUrl,_that.agentId,_that.agentName,_that.redirectUris,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateOAuthClientResponse implements CreateOAuthClientResponse {
  const _CreateOAuthClientResponse({@JsonKey(name: 'client_id') required this.clientId, @JsonKey(name: 'client_secret') required this.clientSecret, @JsonKey(name: 'mcp_url') required this.mcpUrl, @JsonKey(name: 'agent_id') required this.agentId, @JsonKey(name: 'agent_name') required this.agentName, @JsonKey(name: 'redirect_uris') required final  List<String> redirectUris, @JsonKey(name: 'note') required this.note}): _redirectUris = redirectUris;
  factory _CreateOAuthClientResponse.fromJson(Map<String, dynamic> json) => _$CreateOAuthClientResponseFromJson(json);

@override@JsonKey(name: 'client_id') final  String clientId;
@override@JsonKey(name: 'client_secret') final  String clientSecret;
@override@JsonKey(name: 'mcp_url') final  String mcpUrl;
@override@JsonKey(name: 'agent_id') final  String agentId;
@override@JsonKey(name: 'agent_name') final  String agentName;
 final  List<String> _redirectUris;
@override@JsonKey(name: 'redirect_uris') List<String> get redirectUris {
  if (_redirectUris is EqualUnmodifiableListView) return _redirectUris;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_redirectUris);
}

@override@JsonKey(name: 'note') final  String note;

/// Create a copy of CreateOAuthClientResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateOAuthClientResponseCopyWith<_CreateOAuthClientResponse> get copyWith => __$CreateOAuthClientResponseCopyWithImpl<_CreateOAuthClientResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateOAuthClientResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateOAuthClientResponse&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientSecret, clientSecret) || other.clientSecret == clientSecret)&&(identical(other.mcpUrl, mcpUrl) || other.mcpUrl == mcpUrl)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.agentName, agentName) || other.agentName == agentName)&&const DeepCollectionEquality().equals(other._redirectUris, _redirectUris)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientId,clientSecret,mcpUrl,agentId,agentName,const DeepCollectionEquality().hash(_redirectUris),note);

@override
String toString() {
  return 'CreateOAuthClientResponse(clientId: $clientId, clientSecret: $clientSecret, mcpUrl: $mcpUrl, agentId: $agentId, agentName: $agentName, redirectUris: $redirectUris, note: $note)';
}


}

/// @nodoc
abstract mixin class _$CreateOAuthClientResponseCopyWith<$Res> implements $CreateOAuthClientResponseCopyWith<$Res> {
  factory _$CreateOAuthClientResponseCopyWith(_CreateOAuthClientResponse value, $Res Function(_CreateOAuthClientResponse) _then) = __$CreateOAuthClientResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'client_id') String clientId,@JsonKey(name: 'client_secret') String clientSecret,@JsonKey(name: 'mcp_url') String mcpUrl,@JsonKey(name: 'agent_id') String agentId,@JsonKey(name: 'agent_name') String agentName,@JsonKey(name: 'redirect_uris') List<String> redirectUris,@JsonKey(name: 'note') String note
});




}
/// @nodoc
class __$CreateOAuthClientResponseCopyWithImpl<$Res>
    implements _$CreateOAuthClientResponseCopyWith<$Res> {
  __$CreateOAuthClientResponseCopyWithImpl(this._self, this._then);

  final _CreateOAuthClientResponse _self;
  final $Res Function(_CreateOAuthClientResponse) _then;

/// Create a copy of CreateOAuthClientResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientId = null,Object? clientSecret = null,Object? mcpUrl = null,Object? agentId = null,Object? agentName = null,Object? redirectUris = null,Object? note = null,}) {
  return _then(_CreateOAuthClientResponse(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,clientSecret: null == clientSecret ? _self.clientSecret : clientSecret // ignore: cast_nullable_to_non_nullable
as String,mcpUrl: null == mcpUrl ? _self.mcpUrl : mcpUrl // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,agentName: null == agentName ? _self.agentName : agentName // ignore: cast_nullable_to_non_nullable
as String,redirectUris: null == redirectUris ? _self._redirectUris : redirectUris // ignore: cast_nullable_to_non_nullable
as List<String>,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CreateUnboundOAuthClientResponse {

@JsonKey(name: 'client_id') String get clientId;@JsonKey(name: 'client_secret') String get clientSecret;@JsonKey(name: 'mcp_url') String get mcpUrl;@JsonKey(name: 'redirect_uris') List<String> get redirectUris;@JsonKey(name: 'note') String get note;
/// Create a copy of CreateUnboundOAuthClientResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateUnboundOAuthClientResponseCopyWith<CreateUnboundOAuthClientResponse> get copyWith => _$CreateUnboundOAuthClientResponseCopyWithImpl<CreateUnboundOAuthClientResponse>(this as CreateUnboundOAuthClientResponse, _$identity);

  /// Serializes this CreateUnboundOAuthClientResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateUnboundOAuthClientResponse&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientSecret, clientSecret) || other.clientSecret == clientSecret)&&(identical(other.mcpUrl, mcpUrl) || other.mcpUrl == mcpUrl)&&const DeepCollectionEquality().equals(other.redirectUris, redirectUris)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientId,clientSecret,mcpUrl,const DeepCollectionEquality().hash(redirectUris),note);

@override
String toString() {
  return 'CreateUnboundOAuthClientResponse(clientId: $clientId, clientSecret: $clientSecret, mcpUrl: $mcpUrl, redirectUris: $redirectUris, note: $note)';
}


}

/// @nodoc
abstract mixin class $CreateUnboundOAuthClientResponseCopyWith<$Res>  {
  factory $CreateUnboundOAuthClientResponseCopyWith(CreateUnboundOAuthClientResponse value, $Res Function(CreateUnboundOAuthClientResponse) _then) = _$CreateUnboundOAuthClientResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'client_id') String clientId,@JsonKey(name: 'client_secret') String clientSecret,@JsonKey(name: 'mcp_url') String mcpUrl,@JsonKey(name: 'redirect_uris') List<String> redirectUris,@JsonKey(name: 'note') String note
});




}
/// @nodoc
class _$CreateUnboundOAuthClientResponseCopyWithImpl<$Res>
    implements $CreateUnboundOAuthClientResponseCopyWith<$Res> {
  _$CreateUnboundOAuthClientResponseCopyWithImpl(this._self, this._then);

  final CreateUnboundOAuthClientResponse _self;
  final $Res Function(CreateUnboundOAuthClientResponse) _then;

/// Create a copy of CreateUnboundOAuthClientResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientId = null,Object? clientSecret = null,Object? mcpUrl = null,Object? redirectUris = null,Object? note = null,}) {
  return _then(_self.copyWith(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,clientSecret: null == clientSecret ? _self.clientSecret : clientSecret // ignore: cast_nullable_to_non_nullable
as String,mcpUrl: null == mcpUrl ? _self.mcpUrl : mcpUrl // ignore: cast_nullable_to_non_nullable
as String,redirectUris: null == redirectUris ? _self.redirectUris : redirectUris // ignore: cast_nullable_to_non_nullable
as List<String>,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateUnboundOAuthClientResponse].
extension CreateUnboundOAuthClientResponsePatterns on CreateUnboundOAuthClientResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateUnboundOAuthClientResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateUnboundOAuthClientResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateUnboundOAuthClientResponse value)  $default,){
final _that = this;
switch (_that) {
case _CreateUnboundOAuthClientResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateUnboundOAuthClientResponse value)?  $default,){
final _that = this;
switch (_that) {
case _CreateUnboundOAuthClientResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'client_id')  String clientId, @JsonKey(name: 'client_secret')  String clientSecret, @JsonKey(name: 'mcp_url')  String mcpUrl, @JsonKey(name: 'redirect_uris')  List<String> redirectUris, @JsonKey(name: 'note')  String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateUnboundOAuthClientResponse() when $default != null:
return $default(_that.clientId,_that.clientSecret,_that.mcpUrl,_that.redirectUris,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'client_id')  String clientId, @JsonKey(name: 'client_secret')  String clientSecret, @JsonKey(name: 'mcp_url')  String mcpUrl, @JsonKey(name: 'redirect_uris')  List<String> redirectUris, @JsonKey(name: 'note')  String note)  $default,) {final _that = this;
switch (_that) {
case _CreateUnboundOAuthClientResponse():
return $default(_that.clientId,_that.clientSecret,_that.mcpUrl,_that.redirectUris,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'client_id')  String clientId, @JsonKey(name: 'client_secret')  String clientSecret, @JsonKey(name: 'mcp_url')  String mcpUrl, @JsonKey(name: 'redirect_uris')  List<String> redirectUris, @JsonKey(name: 'note')  String note)?  $default,) {final _that = this;
switch (_that) {
case _CreateUnboundOAuthClientResponse() when $default != null:
return $default(_that.clientId,_that.clientSecret,_that.mcpUrl,_that.redirectUris,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateUnboundOAuthClientResponse implements CreateUnboundOAuthClientResponse {
  const _CreateUnboundOAuthClientResponse({@JsonKey(name: 'client_id') required this.clientId, @JsonKey(name: 'client_secret') required this.clientSecret, @JsonKey(name: 'mcp_url') required this.mcpUrl, @JsonKey(name: 'redirect_uris') required final  List<String> redirectUris, @JsonKey(name: 'note') required this.note}): _redirectUris = redirectUris;
  factory _CreateUnboundOAuthClientResponse.fromJson(Map<String, dynamic> json) => _$CreateUnboundOAuthClientResponseFromJson(json);

@override@JsonKey(name: 'client_id') final  String clientId;
@override@JsonKey(name: 'client_secret') final  String clientSecret;
@override@JsonKey(name: 'mcp_url') final  String mcpUrl;
 final  List<String> _redirectUris;
@override@JsonKey(name: 'redirect_uris') List<String> get redirectUris {
  if (_redirectUris is EqualUnmodifiableListView) return _redirectUris;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_redirectUris);
}

@override@JsonKey(name: 'note') final  String note;

/// Create a copy of CreateUnboundOAuthClientResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateUnboundOAuthClientResponseCopyWith<_CreateUnboundOAuthClientResponse> get copyWith => __$CreateUnboundOAuthClientResponseCopyWithImpl<_CreateUnboundOAuthClientResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateUnboundOAuthClientResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateUnboundOAuthClientResponse&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientSecret, clientSecret) || other.clientSecret == clientSecret)&&(identical(other.mcpUrl, mcpUrl) || other.mcpUrl == mcpUrl)&&const DeepCollectionEquality().equals(other._redirectUris, _redirectUris)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientId,clientSecret,mcpUrl,const DeepCollectionEquality().hash(_redirectUris),note);

@override
String toString() {
  return 'CreateUnboundOAuthClientResponse(clientId: $clientId, clientSecret: $clientSecret, mcpUrl: $mcpUrl, redirectUris: $redirectUris, note: $note)';
}


}

/// @nodoc
abstract mixin class _$CreateUnboundOAuthClientResponseCopyWith<$Res> implements $CreateUnboundOAuthClientResponseCopyWith<$Res> {
  factory _$CreateUnboundOAuthClientResponseCopyWith(_CreateUnboundOAuthClientResponse value, $Res Function(_CreateUnboundOAuthClientResponse) _then) = __$CreateUnboundOAuthClientResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'client_id') String clientId,@JsonKey(name: 'client_secret') String clientSecret,@JsonKey(name: 'mcp_url') String mcpUrl,@JsonKey(name: 'redirect_uris') List<String> redirectUris,@JsonKey(name: 'note') String note
});




}
/// @nodoc
class __$CreateUnboundOAuthClientResponseCopyWithImpl<$Res>
    implements _$CreateUnboundOAuthClientResponseCopyWith<$Res> {
  __$CreateUnboundOAuthClientResponseCopyWithImpl(this._self, this._then);

  final _CreateUnboundOAuthClientResponse _self;
  final $Res Function(_CreateUnboundOAuthClientResponse) _then;

/// Create a copy of CreateUnboundOAuthClientResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientId = null,Object? clientSecret = null,Object? mcpUrl = null,Object? redirectUris = null,Object? note = null,}) {
  return _then(_CreateUnboundOAuthClientResponse(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,clientSecret: null == clientSecret ? _self.clientSecret : clientSecret // ignore: cast_nullable_to_non_nullable
as String,mcpUrl: null == mcpUrl ? _self.mcpUrl : mcpUrl // ignore: cast_nullable_to_non_nullable
as String,redirectUris: null == redirectUris ? _self._redirectUris : redirectUris // ignore: cast_nullable_to_non_nullable
as List<String>,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DeleteNoteResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'open_notes_for_agent') int get openNotesForAgent;@JsonKey(name: 'open_notes_for_operator') int get openNotesForOperator;@JsonKey(name: 'note_id') String get noteId;@JsonKey(name: 'deleted') bool get deleted;
/// Create a copy of DeleteNoteResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteNoteResponseCopyWith<DeleteNoteResponse> get copyWith => _$DeleteNoteResponseCopyWithImpl<DeleteNoteResponse>(this as DeleteNoteResponse, _$identity);

  /// Serializes this DeleteNoteResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteNoteResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.deleted, deleted) || other.deleted == deleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,openNotesForAgent,openNotesForOperator,noteId,deleted);

@override
String toString() {
  return 'DeleteNoteResponse(publicId: $publicId, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, noteId: $noteId, deleted: $deleted)';
}


}

/// @nodoc
abstract mixin class $DeleteNoteResponseCopyWith<$Res>  {
  factory $DeleteNoteResponseCopyWith(DeleteNoteResponse value, $Res Function(DeleteNoteResponse) _then) = _$DeleteNoteResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'note_id') String noteId,@JsonKey(name: 'deleted') bool deleted
});




}
/// @nodoc
class _$DeleteNoteResponseCopyWithImpl<$Res>
    implements $DeleteNoteResponseCopyWith<$Res> {
  _$DeleteNoteResponseCopyWithImpl(this._self, this._then);

  final DeleteNoteResponse _self;
  final $Res Function(DeleteNoteResponse) _then;

/// Create a copy of DeleteNoteResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? noteId = null,Object? deleted = null,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,noteId: null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DeleteNoteResponse].
extension DeleteNoteResponsePatterns on DeleteNoteResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeleteNoteResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeleteNoteResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeleteNoteResponse value)  $default,){
final _that = this;
switch (_that) {
case _DeleteNoteResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeleteNoteResponse value)?  $default,){
final _that = this;
switch (_that) {
case _DeleteNoteResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'note_id')  String noteId, @JsonKey(name: 'deleted')  bool deleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeleteNoteResponse() when $default != null:
return $default(_that.publicId,_that.openNotesForAgent,_that.openNotesForOperator,_that.noteId,_that.deleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'note_id')  String noteId, @JsonKey(name: 'deleted')  bool deleted)  $default,) {final _that = this;
switch (_that) {
case _DeleteNoteResponse():
return $default(_that.publicId,_that.openNotesForAgent,_that.openNotesForOperator,_that.noteId,_that.deleted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'note_id')  String noteId, @JsonKey(name: 'deleted')  bool deleted)?  $default,) {final _that = this;
switch (_that) {
case _DeleteNoteResponse() when $default != null:
return $default(_that.publicId,_that.openNotesForAgent,_that.openNotesForOperator,_that.noteId,_that.deleted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeleteNoteResponse implements DeleteNoteResponse {
  const _DeleteNoteResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'open_notes_for_agent') required this.openNotesForAgent, @JsonKey(name: 'open_notes_for_operator') required this.openNotesForOperator, @JsonKey(name: 'note_id') required this.noteId, @JsonKey(name: 'deleted') required this.deleted});
  factory _DeleteNoteResponse.fromJson(Map<String, dynamic> json) => _$DeleteNoteResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'open_notes_for_agent') final  int openNotesForAgent;
@override@JsonKey(name: 'open_notes_for_operator') final  int openNotesForOperator;
@override@JsonKey(name: 'note_id') final  String noteId;
@override@JsonKey(name: 'deleted') final  bool deleted;

/// Create a copy of DeleteNoteResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeleteNoteResponseCopyWith<_DeleteNoteResponse> get copyWith => __$DeleteNoteResponseCopyWithImpl<_DeleteNoteResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeleteNoteResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeleteNoteResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.deleted, deleted) || other.deleted == deleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,openNotesForAgent,openNotesForOperator,noteId,deleted);

@override
String toString() {
  return 'DeleteNoteResponse(publicId: $publicId, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, noteId: $noteId, deleted: $deleted)';
}


}

/// @nodoc
abstract mixin class _$DeleteNoteResponseCopyWith<$Res> implements $DeleteNoteResponseCopyWith<$Res> {
  factory _$DeleteNoteResponseCopyWith(_DeleteNoteResponse value, $Res Function(_DeleteNoteResponse) _then) = __$DeleteNoteResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'note_id') String noteId,@JsonKey(name: 'deleted') bool deleted
});




}
/// @nodoc
class __$DeleteNoteResponseCopyWithImpl<$Res>
    implements _$DeleteNoteResponseCopyWith<$Res> {
  __$DeleteNoteResponseCopyWithImpl(this._self, this._then);

  final _DeleteNoteResponse _self;
  final $Res Function(_DeleteNoteResponse) _then;

/// Create a copy of DeleteNoteResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? noteId = null,Object? deleted = null,}) {
  return _then(_DeleteNoteResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,noteId: null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$DiffSide {

@JsonKey(name: 'version') int get version;@JsonKey(name: 'source_format') String get sourceFormat;@JsonKey(name: 'script_profile') String get scriptProfile;@JsonKey(name: 'sanitizer_v') String get sanitizerV;@JsonKey(name: 'title') String? get title;@JsonKey(name: 'description') String? get description;
/// Create a copy of DiffSide
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiffSideCopyWith<DiffSide> get copyWith => _$DiffSideCopyWithImpl<DiffSide>(this as DiffSide, _$identity);

  /// Serializes this DiffSide to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiffSide&&(identical(other.version, version) || other.version == version)&&(identical(other.sourceFormat, sourceFormat) || other.sourceFormat == sourceFormat)&&(identical(other.scriptProfile, scriptProfile) || other.scriptProfile == scriptProfile)&&(identical(other.sanitizerV, sanitizerV) || other.sanitizerV == sanitizerV)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,sourceFormat,scriptProfile,sanitizerV,title,description);

@override
String toString() {
  return 'DiffSide(version: $version, sourceFormat: $sourceFormat, scriptProfile: $scriptProfile, sanitizerV: $sanitizerV, title: $title, description: $description)';
}


}

/// @nodoc
abstract mixin class $DiffSideCopyWith<$Res>  {
  factory $DiffSideCopyWith(DiffSide value, $Res Function(DiffSide) _then) = _$DiffSideCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'version') int version,@JsonKey(name: 'source_format') String sourceFormat,@JsonKey(name: 'script_profile') String scriptProfile,@JsonKey(name: 'sanitizer_v') String sanitizerV,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description
});




}
/// @nodoc
class _$DiffSideCopyWithImpl<$Res>
    implements $DiffSideCopyWith<$Res> {
  _$DiffSideCopyWithImpl(this._self, this._then);

  final DiffSide _self;
  final $Res Function(DiffSide) _then;

/// Create a copy of DiffSide
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? sourceFormat = null,Object? scriptProfile = null,Object? sanitizerV = null,Object? title = freezed,Object? description = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,sourceFormat: null == sourceFormat ? _self.sourceFormat : sourceFormat // ignore: cast_nullable_to_non_nullable
as String,scriptProfile: null == scriptProfile ? _self.scriptProfile : scriptProfile // ignore: cast_nullable_to_non_nullable
as String,sanitizerV: null == sanitizerV ? _self.sanitizerV : sanitizerV // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DiffSide].
extension DiffSidePatterns on DiffSide {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiffSide value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiffSide() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiffSide value)  $default,){
final _that = this;
switch (_that) {
case _DiffSide():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiffSide value)?  $default,){
final _that = this;
switch (_that) {
case _DiffSide() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'version')  int version, @JsonKey(name: 'source_format')  String sourceFormat, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiffSide() when $default != null:
return $default(_that.version,_that.sourceFormat,_that.scriptProfile,_that.sanitizerV,_that.title,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'version')  int version, @JsonKey(name: 'source_format')  String sourceFormat, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description)  $default,) {final _that = this;
switch (_that) {
case _DiffSide():
return $default(_that.version,_that.sourceFormat,_that.scriptProfile,_that.sanitizerV,_that.title,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'version')  int version, @JsonKey(name: 'source_format')  String sourceFormat, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description)?  $default,) {final _that = this;
switch (_that) {
case _DiffSide() when $default != null:
return $default(_that.version,_that.sourceFormat,_that.scriptProfile,_that.sanitizerV,_that.title,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiffSide implements DiffSide {
  const _DiffSide({@JsonKey(name: 'version') required this.version, @JsonKey(name: 'source_format') required this.sourceFormat, @JsonKey(name: 'script_profile') required this.scriptProfile, @JsonKey(name: 'sanitizer_v') required this.sanitizerV, @JsonKey(name: 'title') this.title, @JsonKey(name: 'description') this.description});
  factory _DiffSide.fromJson(Map<String, dynamic> json) => _$DiffSideFromJson(json);

@override@JsonKey(name: 'version') final  int version;
@override@JsonKey(name: 'source_format') final  String sourceFormat;
@override@JsonKey(name: 'script_profile') final  String scriptProfile;
@override@JsonKey(name: 'sanitizer_v') final  String sanitizerV;
@override@JsonKey(name: 'title') final  String? title;
@override@JsonKey(name: 'description') final  String? description;

/// Create a copy of DiffSide
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiffSideCopyWith<_DiffSide> get copyWith => __$DiffSideCopyWithImpl<_DiffSide>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiffSideToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiffSide&&(identical(other.version, version) || other.version == version)&&(identical(other.sourceFormat, sourceFormat) || other.sourceFormat == sourceFormat)&&(identical(other.scriptProfile, scriptProfile) || other.scriptProfile == scriptProfile)&&(identical(other.sanitizerV, sanitizerV) || other.sanitizerV == sanitizerV)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,sourceFormat,scriptProfile,sanitizerV,title,description);

@override
String toString() {
  return 'DiffSide(version: $version, sourceFormat: $sourceFormat, scriptProfile: $scriptProfile, sanitizerV: $sanitizerV, title: $title, description: $description)';
}


}

/// @nodoc
abstract mixin class _$DiffSideCopyWith<$Res> implements $DiffSideCopyWith<$Res> {
  factory _$DiffSideCopyWith(_DiffSide value, $Res Function(_DiffSide) _then) = __$DiffSideCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'version') int version,@JsonKey(name: 'source_format') String sourceFormat,@JsonKey(name: 'script_profile') String scriptProfile,@JsonKey(name: 'sanitizer_v') String sanitizerV,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description
});




}
/// @nodoc
class __$DiffSideCopyWithImpl<$Res>
    implements _$DiffSideCopyWith<$Res> {
  __$DiffSideCopyWithImpl(this._self, this._then);

  final _DiffSide _self;
  final $Res Function(_DiffSide) _then;

/// Create a copy of DiffSide
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? sourceFormat = null,Object? scriptProfile = null,Object? sanitizerV = null,Object? title = freezed,Object? description = freezed,}) {
  return _then(_DiffSide(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,sourceFormat: null == sourceFormat ? _self.sourceFormat : sourceFormat // ignore: cast_nullable_to_non_nullable
as String,scriptProfile: null == scriptProfile ? _self.scriptProfile : scriptProfile // ignore: cast_nullable_to_non_nullable
as String,sanitizerV: null == sanitizerV ? _self.sanitizerV : sanitizerV // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DocumentDiffResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'representation') String get representation;@JsonKey(name: 'format') String get format;@JsonKey(name: 'from') DiffSide get from;@JsonKey(name: 'to') DiffSide get to;@JsonKey(name: 'current_version') int get currentVersion;@JsonKey(name: 'tags') List<String> get tags;@JsonKey(name: 'status') String get status;@JsonKey(name: 'identical') bool get identicalValue;@JsonKey(name: 'markup_only') bool get markupOnly;@JsonKey(name: 'unshown_markup') bool get unshownMarkup;@JsonKey(name: 'unified') String get unified;@JsonKey(name: 'truncated') bool get truncated;@JsonKey(name: 'truncated_by') List<String> get truncatedBy;@JsonKey(name: 'published_version') int? get publishedVersion;@JsonKey(name: 'converter_v') String? get converterV;@JsonKey(name: 'slug') String? get slug;@JsonKey(name: 'superseded_by') String? get supersededBy;@JsonKey(name: 'added') int? get added;@JsonKey(name: 'removed') int? get removed;@JsonKey(name: 'unsanitized') bool? get unsanitized;
/// Create a copy of DocumentDiffResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentDiffResponseCopyWith<DocumentDiffResponse> get copyWith => _$DocumentDiffResponseCopyWithImpl<DocumentDiffResponse>(this as DocumentDiffResponse, _$identity);

  /// Serializes this DocumentDiffResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentDiffResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.representation, representation) || other.representation == representation)&&(identical(other.format, format) || other.format == format)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.currentVersion, currentVersion) || other.currentVersion == currentVersion)&&const DeepCollectionEquality().equals(other.tags, tags)&&(identical(other.status, status) || other.status == status)&&(identical(other.identicalValue, identicalValue) || other.identicalValue == identicalValue)&&(identical(other.markupOnly, markupOnly) || other.markupOnly == markupOnly)&&(identical(other.unshownMarkup, unshownMarkup) || other.unshownMarkup == unshownMarkup)&&(identical(other.unified, unified) || other.unified == unified)&&(identical(other.truncated, truncated) || other.truncated == truncated)&&const DeepCollectionEquality().equals(other.truncatedBy, truncatedBy)&&(identical(other.publishedVersion, publishedVersion) || other.publishedVersion == publishedVersion)&&(identical(other.converterV, converterV) || other.converterV == converterV)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy)&&(identical(other.added, added) || other.added == added)&&(identical(other.removed, removed) || other.removed == removed)&&(identical(other.unsanitized, unsanitized) || other.unsanitized == unsanitized));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,publicId,representation,format,from,to,currentVersion,const DeepCollectionEquality().hash(tags),status,identicalValue,markupOnly,unshownMarkup,unified,truncated,const DeepCollectionEquality().hash(truncatedBy),publishedVersion,converterV,slug,supersededBy,added,removed,unsanitized]);

@override
String toString() {
  return 'DocumentDiffResponse(publicId: $publicId, representation: $representation, format: $format, from: $from, to: $to, currentVersion: $currentVersion, tags: $tags, status: $status, identicalValue: $identicalValue, markupOnly: $markupOnly, unshownMarkup: $unshownMarkup, unified: $unified, truncated: $truncated, truncatedBy: $truncatedBy, publishedVersion: $publishedVersion, converterV: $converterV, slug: $slug, supersededBy: $supersededBy, added: $added, removed: $removed, unsanitized: $unsanitized)';
}


}

/// @nodoc
abstract mixin class $DocumentDiffResponseCopyWith<$Res>  {
  factory $DocumentDiffResponseCopyWith(DocumentDiffResponse value, $Res Function(DocumentDiffResponse) _then) = _$DocumentDiffResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'representation') String representation,@JsonKey(name: 'format') String format,@JsonKey(name: 'from') DiffSide from,@JsonKey(name: 'to') DiffSide to,@JsonKey(name: 'current_version') int currentVersion,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'status') String status,@JsonKey(name: 'identical') bool identicalValue,@JsonKey(name: 'markup_only') bool markupOnly,@JsonKey(name: 'unshown_markup') bool unshownMarkup,@JsonKey(name: 'unified') String unified,@JsonKey(name: 'truncated') bool truncated,@JsonKey(name: 'truncated_by') List<String> truncatedBy,@JsonKey(name: 'published_version') int? publishedVersion,@JsonKey(name: 'converter_v') String? converterV,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'superseded_by') String? supersededBy,@JsonKey(name: 'added') int? added,@JsonKey(name: 'removed') int? removed,@JsonKey(name: 'unsanitized') bool? unsanitized
});


$DiffSideCopyWith<$Res> get from;$DiffSideCopyWith<$Res> get to;

}
/// @nodoc
class _$DocumentDiffResponseCopyWithImpl<$Res>
    implements $DocumentDiffResponseCopyWith<$Res> {
  _$DocumentDiffResponseCopyWithImpl(this._self, this._then);

  final DocumentDiffResponse _self;
  final $Res Function(DocumentDiffResponse) _then;

/// Create a copy of DocumentDiffResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? representation = null,Object? format = null,Object? from = null,Object? to = null,Object? currentVersion = null,Object? tags = null,Object? status = null,Object? identicalValue = null,Object? markupOnly = null,Object? unshownMarkup = null,Object? unified = null,Object? truncated = null,Object? truncatedBy = null,Object? publishedVersion = freezed,Object? converterV = freezed,Object? slug = freezed,Object? supersededBy = freezed,Object? added = freezed,Object? removed = freezed,Object? unsanitized = freezed,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,representation: null == representation ? _self.representation : representation // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DiffSide,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DiffSide,currentVersion: null == currentVersion ? _self.currentVersion : currentVersion // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,identicalValue: null == identicalValue ? _self.identicalValue : identicalValue // ignore: cast_nullable_to_non_nullable
as bool,markupOnly: null == markupOnly ? _self.markupOnly : markupOnly // ignore: cast_nullable_to_non_nullable
as bool,unshownMarkup: null == unshownMarkup ? _self.unshownMarkup : unshownMarkup // ignore: cast_nullable_to_non_nullable
as bool,unified: null == unified ? _self.unified : unified // ignore: cast_nullable_to_non_nullable
as String,truncated: null == truncated ? _self.truncated : truncated // ignore: cast_nullable_to_non_nullable
as bool,truncatedBy: null == truncatedBy ? _self.truncatedBy : truncatedBy // ignore: cast_nullable_to_non_nullable
as List<String>,publishedVersion: freezed == publishedVersion ? _self.publishedVersion : publishedVersion // ignore: cast_nullable_to_non_nullable
as int?,converterV: freezed == converterV ? _self.converterV : converterV // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,added: freezed == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as int?,removed: freezed == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as int?,unsanitized: freezed == unsanitized ? _self.unsanitized : unsanitized // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}
/// Create a copy of DocumentDiffResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiffSideCopyWith<$Res> get from {
  
  return $DiffSideCopyWith<$Res>(_self.from, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of DocumentDiffResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiffSideCopyWith<$Res> get to {
  
  return $DiffSideCopyWith<$Res>(_self.to, (value) {
    return _then(_self.copyWith(to: value));
  });
}
}


/// Adds pattern-matching-related methods to [DocumentDiffResponse].
extension DocumentDiffResponsePatterns on DocumentDiffResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentDiffResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentDiffResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentDiffResponse value)  $default,){
final _that = this;
switch (_that) {
case _DocumentDiffResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentDiffResponse value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentDiffResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'representation')  String representation, @JsonKey(name: 'format')  String format, @JsonKey(name: 'from')  DiffSide from, @JsonKey(name: 'to')  DiffSide to, @JsonKey(name: 'current_version')  int currentVersion, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'identical')  bool identicalValue, @JsonKey(name: 'markup_only')  bool markupOnly, @JsonKey(name: 'unshown_markup')  bool unshownMarkup, @JsonKey(name: 'unified')  String unified, @JsonKey(name: 'truncated')  bool truncated, @JsonKey(name: 'truncated_by')  List<String> truncatedBy, @JsonKey(name: 'published_version')  int? publishedVersion, @JsonKey(name: 'converter_v')  String? converterV, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy, @JsonKey(name: 'added')  int? added, @JsonKey(name: 'removed')  int? removed, @JsonKey(name: 'unsanitized')  bool? unsanitized)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentDiffResponse() when $default != null:
return $default(_that.publicId,_that.representation,_that.format,_that.from,_that.to,_that.currentVersion,_that.tags,_that.status,_that.identicalValue,_that.markupOnly,_that.unshownMarkup,_that.unified,_that.truncated,_that.truncatedBy,_that.publishedVersion,_that.converterV,_that.slug,_that.supersededBy,_that.added,_that.removed,_that.unsanitized);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'representation')  String representation, @JsonKey(name: 'format')  String format, @JsonKey(name: 'from')  DiffSide from, @JsonKey(name: 'to')  DiffSide to, @JsonKey(name: 'current_version')  int currentVersion, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'identical')  bool identicalValue, @JsonKey(name: 'markup_only')  bool markupOnly, @JsonKey(name: 'unshown_markup')  bool unshownMarkup, @JsonKey(name: 'unified')  String unified, @JsonKey(name: 'truncated')  bool truncated, @JsonKey(name: 'truncated_by')  List<String> truncatedBy, @JsonKey(name: 'published_version')  int? publishedVersion, @JsonKey(name: 'converter_v')  String? converterV, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy, @JsonKey(name: 'added')  int? added, @JsonKey(name: 'removed')  int? removed, @JsonKey(name: 'unsanitized')  bool? unsanitized)  $default,) {final _that = this;
switch (_that) {
case _DocumentDiffResponse():
return $default(_that.publicId,_that.representation,_that.format,_that.from,_that.to,_that.currentVersion,_that.tags,_that.status,_that.identicalValue,_that.markupOnly,_that.unshownMarkup,_that.unified,_that.truncated,_that.truncatedBy,_that.publishedVersion,_that.converterV,_that.slug,_that.supersededBy,_that.added,_that.removed,_that.unsanitized);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'representation')  String representation, @JsonKey(name: 'format')  String format, @JsonKey(name: 'from')  DiffSide from, @JsonKey(name: 'to')  DiffSide to, @JsonKey(name: 'current_version')  int currentVersion, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'identical')  bool identicalValue, @JsonKey(name: 'markup_only')  bool markupOnly, @JsonKey(name: 'unshown_markup')  bool unshownMarkup, @JsonKey(name: 'unified')  String unified, @JsonKey(name: 'truncated')  bool truncated, @JsonKey(name: 'truncated_by')  List<String> truncatedBy, @JsonKey(name: 'published_version')  int? publishedVersion, @JsonKey(name: 'converter_v')  String? converterV, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy, @JsonKey(name: 'added')  int? added, @JsonKey(name: 'removed')  int? removed, @JsonKey(name: 'unsanitized')  bool? unsanitized)?  $default,) {final _that = this;
switch (_that) {
case _DocumentDiffResponse() when $default != null:
return $default(_that.publicId,_that.representation,_that.format,_that.from,_that.to,_that.currentVersion,_that.tags,_that.status,_that.identicalValue,_that.markupOnly,_that.unshownMarkup,_that.unified,_that.truncated,_that.truncatedBy,_that.publishedVersion,_that.converterV,_that.slug,_that.supersededBy,_that.added,_that.removed,_that.unsanitized);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DocumentDiffResponse implements DocumentDiffResponse {
  const _DocumentDiffResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'representation') required this.representation, @JsonKey(name: 'format') required this.format, @JsonKey(name: 'from') required this.from, @JsonKey(name: 'to') required this.to, @JsonKey(name: 'current_version') required this.currentVersion, @JsonKey(name: 'tags') required final  List<String> tags, @JsonKey(name: 'status') required this.status, @JsonKey(name: 'identical') required this.identicalValue, @JsonKey(name: 'markup_only') required this.markupOnly, @JsonKey(name: 'unshown_markup') required this.unshownMarkup, @JsonKey(name: 'unified') required this.unified, @JsonKey(name: 'truncated') required this.truncated, @JsonKey(name: 'truncated_by') required final  List<String> truncatedBy, @JsonKey(name: 'published_version') this.publishedVersion, @JsonKey(name: 'converter_v') this.converterV, @JsonKey(name: 'slug') this.slug, @JsonKey(name: 'superseded_by') this.supersededBy, @JsonKey(name: 'added') this.added, @JsonKey(name: 'removed') this.removed, @JsonKey(name: 'unsanitized') this.unsanitized}): _tags = tags,_truncatedBy = truncatedBy;
  factory _DocumentDiffResponse.fromJson(Map<String, dynamic> json) => _$DocumentDiffResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'representation') final  String representation;
@override@JsonKey(name: 'format') final  String format;
@override@JsonKey(name: 'from') final  DiffSide from;
@override@JsonKey(name: 'to') final  DiffSide to;
@override@JsonKey(name: 'current_version') final  int currentVersion;
 final  List<String> _tags;
@override@JsonKey(name: 'tags') List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey(name: 'status') final  String status;
@override@JsonKey(name: 'identical') final  bool identicalValue;
@override@JsonKey(name: 'markup_only') final  bool markupOnly;
@override@JsonKey(name: 'unshown_markup') final  bool unshownMarkup;
@override@JsonKey(name: 'unified') final  String unified;
@override@JsonKey(name: 'truncated') final  bool truncated;
 final  List<String> _truncatedBy;
@override@JsonKey(name: 'truncated_by') List<String> get truncatedBy {
  if (_truncatedBy is EqualUnmodifiableListView) return _truncatedBy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_truncatedBy);
}

@override@JsonKey(name: 'published_version') final  int? publishedVersion;
@override@JsonKey(name: 'converter_v') final  String? converterV;
@override@JsonKey(name: 'slug') final  String? slug;
@override@JsonKey(name: 'superseded_by') final  String? supersededBy;
@override@JsonKey(name: 'added') final  int? added;
@override@JsonKey(name: 'removed') final  int? removed;
@override@JsonKey(name: 'unsanitized') final  bool? unsanitized;

/// Create a copy of DocumentDiffResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentDiffResponseCopyWith<_DocumentDiffResponse> get copyWith => __$DocumentDiffResponseCopyWithImpl<_DocumentDiffResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DocumentDiffResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentDiffResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.representation, representation) || other.representation == representation)&&(identical(other.format, format) || other.format == format)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.currentVersion, currentVersion) || other.currentVersion == currentVersion)&&const DeepCollectionEquality().equals(other._tags, _tags)&&(identical(other.status, status) || other.status == status)&&(identical(other.identicalValue, identicalValue) || other.identicalValue == identicalValue)&&(identical(other.markupOnly, markupOnly) || other.markupOnly == markupOnly)&&(identical(other.unshownMarkup, unshownMarkup) || other.unshownMarkup == unshownMarkup)&&(identical(other.unified, unified) || other.unified == unified)&&(identical(other.truncated, truncated) || other.truncated == truncated)&&const DeepCollectionEquality().equals(other._truncatedBy, _truncatedBy)&&(identical(other.publishedVersion, publishedVersion) || other.publishedVersion == publishedVersion)&&(identical(other.converterV, converterV) || other.converterV == converterV)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy)&&(identical(other.added, added) || other.added == added)&&(identical(other.removed, removed) || other.removed == removed)&&(identical(other.unsanitized, unsanitized) || other.unsanitized == unsanitized));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,publicId,representation,format,from,to,currentVersion,const DeepCollectionEquality().hash(_tags),status,identicalValue,markupOnly,unshownMarkup,unified,truncated,const DeepCollectionEquality().hash(_truncatedBy),publishedVersion,converterV,slug,supersededBy,added,removed,unsanitized]);

@override
String toString() {
  return 'DocumentDiffResponse(publicId: $publicId, representation: $representation, format: $format, from: $from, to: $to, currentVersion: $currentVersion, tags: $tags, status: $status, identicalValue: $identicalValue, markupOnly: $markupOnly, unshownMarkup: $unshownMarkup, unified: $unified, truncated: $truncated, truncatedBy: $truncatedBy, publishedVersion: $publishedVersion, converterV: $converterV, slug: $slug, supersededBy: $supersededBy, added: $added, removed: $removed, unsanitized: $unsanitized)';
}


}

/// @nodoc
abstract mixin class _$DocumentDiffResponseCopyWith<$Res> implements $DocumentDiffResponseCopyWith<$Res> {
  factory _$DocumentDiffResponseCopyWith(_DocumentDiffResponse value, $Res Function(_DocumentDiffResponse) _then) = __$DocumentDiffResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'representation') String representation,@JsonKey(name: 'format') String format,@JsonKey(name: 'from') DiffSide from,@JsonKey(name: 'to') DiffSide to,@JsonKey(name: 'current_version') int currentVersion,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'status') String status,@JsonKey(name: 'identical') bool identicalValue,@JsonKey(name: 'markup_only') bool markupOnly,@JsonKey(name: 'unshown_markup') bool unshownMarkup,@JsonKey(name: 'unified') String unified,@JsonKey(name: 'truncated') bool truncated,@JsonKey(name: 'truncated_by') List<String> truncatedBy,@JsonKey(name: 'published_version') int? publishedVersion,@JsonKey(name: 'converter_v') String? converterV,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'superseded_by') String? supersededBy,@JsonKey(name: 'added') int? added,@JsonKey(name: 'removed') int? removed,@JsonKey(name: 'unsanitized') bool? unsanitized
});


@override $DiffSideCopyWith<$Res> get from;@override $DiffSideCopyWith<$Res> get to;

}
/// @nodoc
class __$DocumentDiffResponseCopyWithImpl<$Res>
    implements _$DocumentDiffResponseCopyWith<$Res> {
  __$DocumentDiffResponseCopyWithImpl(this._self, this._then);

  final _DocumentDiffResponse _self;
  final $Res Function(_DocumentDiffResponse) _then;

/// Create a copy of DocumentDiffResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? representation = null,Object? format = null,Object? from = null,Object? to = null,Object? currentVersion = null,Object? tags = null,Object? status = null,Object? identicalValue = null,Object? markupOnly = null,Object? unshownMarkup = null,Object? unified = null,Object? truncated = null,Object? truncatedBy = null,Object? publishedVersion = freezed,Object? converterV = freezed,Object? slug = freezed,Object? supersededBy = freezed,Object? added = freezed,Object? removed = freezed,Object? unsanitized = freezed,}) {
  return _then(_DocumentDiffResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,representation: null == representation ? _self.representation : representation // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DiffSide,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DiffSide,currentVersion: null == currentVersion ? _self.currentVersion : currentVersion // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,identicalValue: null == identicalValue ? _self.identicalValue : identicalValue // ignore: cast_nullable_to_non_nullable
as bool,markupOnly: null == markupOnly ? _self.markupOnly : markupOnly // ignore: cast_nullable_to_non_nullable
as bool,unshownMarkup: null == unshownMarkup ? _self.unshownMarkup : unshownMarkup // ignore: cast_nullable_to_non_nullable
as bool,unified: null == unified ? _self.unified : unified // ignore: cast_nullable_to_non_nullable
as String,truncated: null == truncated ? _self.truncated : truncated // ignore: cast_nullable_to_non_nullable
as bool,truncatedBy: null == truncatedBy ? _self._truncatedBy : truncatedBy // ignore: cast_nullable_to_non_nullable
as List<String>,publishedVersion: freezed == publishedVersion ? _self.publishedVersion : publishedVersion // ignore: cast_nullable_to_non_nullable
as int?,converterV: freezed == converterV ? _self.converterV : converterV // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,added: freezed == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as int?,removed: freezed == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as int?,unsanitized: freezed == unsanitized ? _self.unsanitized : unsanitized // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of DocumentDiffResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiffSideCopyWith<$Res> get from {
  
  return $DiffSideCopyWith<$Res>(_self.from, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of DocumentDiffResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiffSideCopyWith<$Res> get to {
  
  return $DiffSideCopyWith<$Res>(_self.to, (value) {
    return _then(_self.copyWith(to: value));
  });
}
}


/// @nodoc
mixin _$DocumentLinksResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'backlinks') List<DocumentListing> get backlinks;@JsonKey(name: 'outbound') List<OutboundLink> get outbound;
/// Create a copy of DocumentLinksResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentLinksResponseCopyWith<DocumentLinksResponse> get copyWith => _$DocumentLinksResponseCopyWithImpl<DocumentLinksResponse>(this as DocumentLinksResponse, _$identity);

  /// Serializes this DocumentLinksResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentLinksResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&const DeepCollectionEquality().equals(other.backlinks, backlinks)&&const DeepCollectionEquality().equals(other.outbound, outbound));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,const DeepCollectionEquality().hash(backlinks),const DeepCollectionEquality().hash(outbound));

@override
String toString() {
  return 'DocumentLinksResponse(publicId: $publicId, backlinks: $backlinks, outbound: $outbound)';
}


}

/// @nodoc
abstract mixin class $DocumentLinksResponseCopyWith<$Res>  {
  factory $DocumentLinksResponseCopyWith(DocumentLinksResponse value, $Res Function(DocumentLinksResponse) _then) = _$DocumentLinksResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'backlinks') List<DocumentListing> backlinks,@JsonKey(name: 'outbound') List<OutboundLink> outbound
});




}
/// @nodoc
class _$DocumentLinksResponseCopyWithImpl<$Res>
    implements $DocumentLinksResponseCopyWith<$Res> {
  _$DocumentLinksResponseCopyWithImpl(this._self, this._then);

  final DocumentLinksResponse _self;
  final $Res Function(DocumentLinksResponse) _then;

/// Create a copy of DocumentLinksResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? backlinks = null,Object? outbound = null,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,backlinks: null == backlinks ? _self.backlinks : backlinks // ignore: cast_nullable_to_non_nullable
as List<DocumentListing>,outbound: null == outbound ? _self.outbound : outbound // ignore: cast_nullable_to_non_nullable
as List<OutboundLink>,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentLinksResponse].
extension DocumentLinksResponsePatterns on DocumentLinksResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentLinksResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentLinksResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentLinksResponse value)  $default,){
final _that = this;
switch (_that) {
case _DocumentLinksResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentLinksResponse value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentLinksResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'backlinks')  List<DocumentListing> backlinks, @JsonKey(name: 'outbound')  List<OutboundLink> outbound)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentLinksResponse() when $default != null:
return $default(_that.publicId,_that.backlinks,_that.outbound);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'backlinks')  List<DocumentListing> backlinks, @JsonKey(name: 'outbound')  List<OutboundLink> outbound)  $default,) {final _that = this;
switch (_that) {
case _DocumentLinksResponse():
return $default(_that.publicId,_that.backlinks,_that.outbound);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'backlinks')  List<DocumentListing> backlinks, @JsonKey(name: 'outbound')  List<OutboundLink> outbound)?  $default,) {final _that = this;
switch (_that) {
case _DocumentLinksResponse() when $default != null:
return $default(_that.publicId,_that.backlinks,_that.outbound);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DocumentLinksResponse implements DocumentLinksResponse {
  const _DocumentLinksResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'backlinks') required final  List<DocumentListing> backlinks, @JsonKey(name: 'outbound') required final  List<OutboundLink> outbound}): _backlinks = backlinks,_outbound = outbound;
  factory _DocumentLinksResponse.fromJson(Map<String, dynamic> json) => _$DocumentLinksResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
 final  List<DocumentListing> _backlinks;
@override@JsonKey(name: 'backlinks') List<DocumentListing> get backlinks {
  if (_backlinks is EqualUnmodifiableListView) return _backlinks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_backlinks);
}

 final  List<OutboundLink> _outbound;
@override@JsonKey(name: 'outbound') List<OutboundLink> get outbound {
  if (_outbound is EqualUnmodifiableListView) return _outbound;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_outbound);
}


/// Create a copy of DocumentLinksResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentLinksResponseCopyWith<_DocumentLinksResponse> get copyWith => __$DocumentLinksResponseCopyWithImpl<_DocumentLinksResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DocumentLinksResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentLinksResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&const DeepCollectionEquality().equals(other._backlinks, _backlinks)&&const DeepCollectionEquality().equals(other._outbound, _outbound));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,const DeepCollectionEquality().hash(_backlinks),const DeepCollectionEquality().hash(_outbound));

@override
String toString() {
  return 'DocumentLinksResponse(publicId: $publicId, backlinks: $backlinks, outbound: $outbound)';
}


}

/// @nodoc
abstract mixin class _$DocumentLinksResponseCopyWith<$Res> implements $DocumentLinksResponseCopyWith<$Res> {
  factory _$DocumentLinksResponseCopyWith(_DocumentLinksResponse value, $Res Function(_DocumentLinksResponse) _then) = __$DocumentLinksResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'backlinks') List<DocumentListing> backlinks,@JsonKey(name: 'outbound') List<OutboundLink> outbound
});




}
/// @nodoc
class __$DocumentLinksResponseCopyWithImpl<$Res>
    implements _$DocumentLinksResponseCopyWith<$Res> {
  __$DocumentLinksResponseCopyWithImpl(this._self, this._then);

  final _DocumentLinksResponse _self;
  final $Res Function(_DocumentLinksResponse) _then;

/// Create a copy of DocumentLinksResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? backlinks = null,Object? outbound = null,}) {
  return _then(_DocumentLinksResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,backlinks: null == backlinks ? _self._backlinks : backlinks // ignore: cast_nullable_to_non_nullable
as List<DocumentListing>,outbound: null == outbound ? _self._outbound : outbound // ignore: cast_nullable_to_non_nullable
as List<OutboundLink>,
  ));
}


}


/// @nodoc
mixin _$DocumentListing {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt;@JsonKey(name: 'created_by_kind') String get createdByKind;@JsonKey(name: 'open_notes_for_agent') int get openNotesForAgent;@JsonKey(name: 'open_notes_for_operator') int get openNotesForOperator;@JsonKey(name: 'tags') List<String> get tags;@JsonKey(name: 'status') String get status;@JsonKey(name: 'visibility') String get visibility;@JsonKey(name: 'current_ver') int? get currentVer;@JsonKey(name: 'current_version_at') DateTime? get currentVersionAt;@JsonKey(name: 'created_by_id') String? get createdById;@JsonKey(name: 'created_by_name') String? get createdByName;@JsonKey(name: 'current_author_kind') String? get currentAuthorKind;@JsonKey(name: 'current_author_id') String? get currentAuthorId;@JsonKey(name: 'current_author_name') String? get currentAuthorName;@JsonKey(name: 'current_author_client_id') String? get currentAuthorClientId;@JsonKey(name: 'current_size') int? get currentSize;@JsonKey(name: 'current_source_sha256') String? get currentSourceSha256;@JsonKey(name: 'published_ver') int? get publishedVer;@JsonKey(name: 'published_source_sha256') String? get publishedSourceSha256;@JsonKey(name: 'current_script_profile') String? get currentScriptProfile;@JsonKey(name: 'published_script_profile') String? get publishedScriptProfile;@JsonKey(name: 'last_note_at') DateTime? get lastNoteAt;@JsonKey(name: 'revoked_at') DateTime? get revokedAt;@JsonKey(name: 'title') String? get title;@JsonKey(name: 'description') String? get description;@JsonKey(name: 'slug') String? get slug;@JsonKey(name: 'superseded_by') String? get supersededBy;
/// Create a copy of DocumentListing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentListingCopyWith<DocumentListing> get copyWith => _$DocumentListingCopyWithImpl<DocumentListing>(this as DocumentListing, _$identity);

  /// Serializes this DocumentListing to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentListing&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.createdByKind, createdByKind) || other.createdByKind == createdByKind)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&const DeepCollectionEquality().equals(other.tags, tags)&&(identical(other.status, status) || other.status == status)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.currentVer, currentVer) || other.currentVer == currentVer)&&(identical(other.currentVersionAt, currentVersionAt) || other.currentVersionAt == currentVersionAt)&&(identical(other.createdById, createdById) || other.createdById == createdById)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.currentAuthorKind, currentAuthorKind) || other.currentAuthorKind == currentAuthorKind)&&(identical(other.currentAuthorId, currentAuthorId) || other.currentAuthorId == currentAuthorId)&&(identical(other.currentAuthorName, currentAuthorName) || other.currentAuthorName == currentAuthorName)&&(identical(other.currentAuthorClientId, currentAuthorClientId) || other.currentAuthorClientId == currentAuthorClientId)&&(identical(other.currentSize, currentSize) || other.currentSize == currentSize)&&(identical(other.currentSourceSha256, currentSourceSha256) || other.currentSourceSha256 == currentSourceSha256)&&(identical(other.publishedVer, publishedVer) || other.publishedVer == publishedVer)&&(identical(other.publishedSourceSha256, publishedSourceSha256) || other.publishedSourceSha256 == publishedSourceSha256)&&(identical(other.currentScriptProfile, currentScriptProfile) || other.currentScriptProfile == currentScriptProfile)&&(identical(other.publishedScriptProfile, publishedScriptProfile) || other.publishedScriptProfile == publishedScriptProfile)&&(identical(other.lastNoteAt, lastNoteAt) || other.lastNoteAt == lastNoteAt)&&(identical(other.revokedAt, revokedAt) || other.revokedAt == revokedAt)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,publicId,createdAt,updatedAt,createdByKind,openNotesForAgent,openNotesForOperator,const DeepCollectionEquality().hash(tags),status,visibility,currentVer,currentVersionAt,createdById,createdByName,currentAuthorKind,currentAuthorId,currentAuthorName,currentAuthorClientId,currentSize,currentSourceSha256,publishedVer,publishedSourceSha256,currentScriptProfile,publishedScriptProfile,lastNoteAt,revokedAt,title,description,slug,supersededBy]);

@override
String toString() {
  return 'DocumentListing(publicId: $publicId, createdAt: $createdAt, updatedAt: $updatedAt, createdByKind: $createdByKind, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, tags: $tags, status: $status, visibility: $visibility, currentVer: $currentVer, currentVersionAt: $currentVersionAt, createdById: $createdById, createdByName: $createdByName, currentAuthorKind: $currentAuthorKind, currentAuthorId: $currentAuthorId, currentAuthorName: $currentAuthorName, currentAuthorClientId: $currentAuthorClientId, currentSize: $currentSize, currentSourceSha256: $currentSourceSha256, publishedVer: $publishedVer, publishedSourceSha256: $publishedSourceSha256, currentScriptProfile: $currentScriptProfile, publishedScriptProfile: $publishedScriptProfile, lastNoteAt: $lastNoteAt, revokedAt: $revokedAt, title: $title, description: $description, slug: $slug, supersededBy: $supersededBy)';
}


}

/// @nodoc
abstract mixin class $DocumentListingCopyWith<$Res>  {
  factory $DocumentListingCopyWith(DocumentListing value, $Res Function(DocumentListing) _then) = _$DocumentListingCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'created_by_kind') String createdByKind,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'status') String status,@JsonKey(name: 'visibility') String visibility,@JsonKey(name: 'current_ver') int? currentVer,@JsonKey(name: 'current_version_at') DateTime? currentVersionAt,@JsonKey(name: 'created_by_id') String? createdById,@JsonKey(name: 'created_by_name') String? createdByName,@JsonKey(name: 'current_author_kind') String? currentAuthorKind,@JsonKey(name: 'current_author_id') String? currentAuthorId,@JsonKey(name: 'current_author_name') String? currentAuthorName,@JsonKey(name: 'current_author_client_id') String? currentAuthorClientId,@JsonKey(name: 'current_size') int? currentSize,@JsonKey(name: 'current_source_sha256') String? currentSourceSha256,@JsonKey(name: 'published_ver') int? publishedVer,@JsonKey(name: 'published_source_sha256') String? publishedSourceSha256,@JsonKey(name: 'current_script_profile') String? currentScriptProfile,@JsonKey(name: 'published_script_profile') String? publishedScriptProfile,@JsonKey(name: 'last_note_at') DateTime? lastNoteAt,@JsonKey(name: 'revoked_at') DateTime? revokedAt,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'superseded_by') String? supersededBy
});




}
/// @nodoc
class _$DocumentListingCopyWithImpl<$Res>
    implements $DocumentListingCopyWith<$Res> {
  _$DocumentListingCopyWithImpl(this._self, this._then);

  final DocumentListing _self;
  final $Res Function(DocumentListing) _then;

/// Create a copy of DocumentListing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? createdAt = null,Object? updatedAt = null,Object? createdByKind = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? tags = null,Object? status = null,Object? visibility = null,Object? currentVer = freezed,Object? currentVersionAt = freezed,Object? createdById = freezed,Object? createdByName = freezed,Object? currentAuthorKind = freezed,Object? currentAuthorId = freezed,Object? currentAuthorName = freezed,Object? currentAuthorClientId = freezed,Object? currentSize = freezed,Object? currentSourceSha256 = freezed,Object? publishedVer = freezed,Object? publishedSourceSha256 = freezed,Object? currentScriptProfile = freezed,Object? publishedScriptProfile = freezed,Object? lastNoteAt = freezed,Object? revokedAt = freezed,Object? title = freezed,Object? description = freezed,Object? slug = freezed,Object? supersededBy = freezed,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByKind: null == createdByKind ? _self.createdByKind : createdByKind // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,currentVer: freezed == currentVer ? _self.currentVer : currentVer // ignore: cast_nullable_to_non_nullable
as int?,currentVersionAt: freezed == currentVersionAt ? _self.currentVersionAt : currentVersionAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdById: freezed == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String?,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorKind: freezed == currentAuthorKind ? _self.currentAuthorKind : currentAuthorKind // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorId: freezed == currentAuthorId ? _self.currentAuthorId : currentAuthorId // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorName: freezed == currentAuthorName ? _self.currentAuthorName : currentAuthorName // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorClientId: freezed == currentAuthorClientId ? _self.currentAuthorClientId : currentAuthorClientId // ignore: cast_nullable_to_non_nullable
as String?,currentSize: freezed == currentSize ? _self.currentSize : currentSize // ignore: cast_nullable_to_non_nullable
as int?,currentSourceSha256: freezed == currentSourceSha256 ? _self.currentSourceSha256 : currentSourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,publishedVer: freezed == publishedVer ? _self.publishedVer : publishedVer // ignore: cast_nullable_to_non_nullable
as int?,publishedSourceSha256: freezed == publishedSourceSha256 ? _self.publishedSourceSha256 : publishedSourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,currentScriptProfile: freezed == currentScriptProfile ? _self.currentScriptProfile : currentScriptProfile // ignore: cast_nullable_to_non_nullable
as String?,publishedScriptProfile: freezed == publishedScriptProfile ? _self.publishedScriptProfile : publishedScriptProfile // ignore: cast_nullable_to_non_nullable
as String?,lastNoteAt: freezed == lastNoteAt ? _self.lastNoteAt : lastNoteAt // ignore: cast_nullable_to_non_nullable
as DateTime?,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentListing].
extension DocumentListingPatterns on DocumentListing {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentListing value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentListing() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentListing value)  $default,){
final _that = this;
switch (_that) {
case _DocumentListing():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentListing value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentListing() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'created_by_kind')  String createdByKind, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'current_ver')  int? currentVer, @JsonKey(name: 'current_version_at')  DateTime? currentVersionAt, @JsonKey(name: 'created_by_id')  String? createdById, @JsonKey(name: 'created_by_name')  String? createdByName, @JsonKey(name: 'current_author_kind')  String? currentAuthorKind, @JsonKey(name: 'current_author_id')  String? currentAuthorId, @JsonKey(name: 'current_author_name')  String? currentAuthorName, @JsonKey(name: 'current_author_client_id')  String? currentAuthorClientId, @JsonKey(name: 'current_size')  int? currentSize, @JsonKey(name: 'current_source_sha256')  String? currentSourceSha256, @JsonKey(name: 'published_ver')  int? publishedVer, @JsonKey(name: 'published_source_sha256')  String? publishedSourceSha256, @JsonKey(name: 'current_script_profile')  String? currentScriptProfile, @JsonKey(name: 'published_script_profile')  String? publishedScriptProfile, @JsonKey(name: 'last_note_at')  DateTime? lastNoteAt, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentListing() when $default != null:
return $default(_that.publicId,_that.createdAt,_that.updatedAt,_that.createdByKind,_that.openNotesForAgent,_that.openNotesForOperator,_that.tags,_that.status,_that.visibility,_that.currentVer,_that.currentVersionAt,_that.createdById,_that.createdByName,_that.currentAuthorKind,_that.currentAuthorId,_that.currentAuthorName,_that.currentAuthorClientId,_that.currentSize,_that.currentSourceSha256,_that.publishedVer,_that.publishedSourceSha256,_that.currentScriptProfile,_that.publishedScriptProfile,_that.lastNoteAt,_that.revokedAt,_that.title,_that.description,_that.slug,_that.supersededBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'created_by_kind')  String createdByKind, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'current_ver')  int? currentVer, @JsonKey(name: 'current_version_at')  DateTime? currentVersionAt, @JsonKey(name: 'created_by_id')  String? createdById, @JsonKey(name: 'created_by_name')  String? createdByName, @JsonKey(name: 'current_author_kind')  String? currentAuthorKind, @JsonKey(name: 'current_author_id')  String? currentAuthorId, @JsonKey(name: 'current_author_name')  String? currentAuthorName, @JsonKey(name: 'current_author_client_id')  String? currentAuthorClientId, @JsonKey(name: 'current_size')  int? currentSize, @JsonKey(name: 'current_source_sha256')  String? currentSourceSha256, @JsonKey(name: 'published_ver')  int? publishedVer, @JsonKey(name: 'published_source_sha256')  String? publishedSourceSha256, @JsonKey(name: 'current_script_profile')  String? currentScriptProfile, @JsonKey(name: 'published_script_profile')  String? publishedScriptProfile, @JsonKey(name: 'last_note_at')  DateTime? lastNoteAt, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy)  $default,) {final _that = this;
switch (_that) {
case _DocumentListing():
return $default(_that.publicId,_that.createdAt,_that.updatedAt,_that.createdByKind,_that.openNotesForAgent,_that.openNotesForOperator,_that.tags,_that.status,_that.visibility,_that.currentVer,_that.currentVersionAt,_that.createdById,_that.createdByName,_that.currentAuthorKind,_that.currentAuthorId,_that.currentAuthorName,_that.currentAuthorClientId,_that.currentSize,_that.currentSourceSha256,_that.publishedVer,_that.publishedSourceSha256,_that.currentScriptProfile,_that.publishedScriptProfile,_that.lastNoteAt,_that.revokedAt,_that.title,_that.description,_that.slug,_that.supersededBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'created_by_kind')  String createdByKind, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'current_ver')  int? currentVer, @JsonKey(name: 'current_version_at')  DateTime? currentVersionAt, @JsonKey(name: 'created_by_id')  String? createdById, @JsonKey(name: 'created_by_name')  String? createdByName, @JsonKey(name: 'current_author_kind')  String? currentAuthorKind, @JsonKey(name: 'current_author_id')  String? currentAuthorId, @JsonKey(name: 'current_author_name')  String? currentAuthorName, @JsonKey(name: 'current_author_client_id')  String? currentAuthorClientId, @JsonKey(name: 'current_size')  int? currentSize, @JsonKey(name: 'current_source_sha256')  String? currentSourceSha256, @JsonKey(name: 'published_ver')  int? publishedVer, @JsonKey(name: 'published_source_sha256')  String? publishedSourceSha256, @JsonKey(name: 'current_script_profile')  String? currentScriptProfile, @JsonKey(name: 'published_script_profile')  String? publishedScriptProfile, @JsonKey(name: 'last_note_at')  DateTime? lastNoteAt, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy)?  $default,) {final _that = this;
switch (_that) {
case _DocumentListing() when $default != null:
return $default(_that.publicId,_that.createdAt,_that.updatedAt,_that.createdByKind,_that.openNotesForAgent,_that.openNotesForOperator,_that.tags,_that.status,_that.visibility,_that.currentVer,_that.currentVersionAt,_that.createdById,_that.createdByName,_that.currentAuthorKind,_that.currentAuthorId,_that.currentAuthorName,_that.currentAuthorClientId,_that.currentSize,_that.currentSourceSha256,_that.publishedVer,_that.publishedSourceSha256,_that.currentScriptProfile,_that.publishedScriptProfile,_that.lastNoteAt,_that.revokedAt,_that.title,_that.description,_that.slug,_that.supersededBy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DocumentListing extends DocumentListing {
  const _DocumentListing({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, @JsonKey(name: 'created_by_kind') required this.createdByKind, @JsonKey(name: 'open_notes_for_agent') required this.openNotesForAgent, @JsonKey(name: 'open_notes_for_operator') required this.openNotesForOperator, @JsonKey(name: 'tags') required final  List<String> tags, @JsonKey(name: 'status') required this.status, @JsonKey(name: 'visibility') required this.visibility, @JsonKey(name: 'current_ver') this.currentVer, @JsonKey(name: 'current_version_at') this.currentVersionAt, @JsonKey(name: 'created_by_id') this.createdById, @JsonKey(name: 'created_by_name') this.createdByName, @JsonKey(name: 'current_author_kind') this.currentAuthorKind, @JsonKey(name: 'current_author_id') this.currentAuthorId, @JsonKey(name: 'current_author_name') this.currentAuthorName, @JsonKey(name: 'current_author_client_id') this.currentAuthorClientId, @JsonKey(name: 'current_size') this.currentSize, @JsonKey(name: 'current_source_sha256') this.currentSourceSha256, @JsonKey(name: 'published_ver') this.publishedVer, @JsonKey(name: 'published_source_sha256') this.publishedSourceSha256, @JsonKey(name: 'current_script_profile') this.currentScriptProfile, @JsonKey(name: 'published_script_profile') this.publishedScriptProfile, @JsonKey(name: 'last_note_at') this.lastNoteAt, @JsonKey(name: 'revoked_at') this.revokedAt, @JsonKey(name: 'title') this.title, @JsonKey(name: 'description') this.description, @JsonKey(name: 'slug') this.slug, @JsonKey(name: 'superseded_by') this.supersededBy}): _tags = tags,super._();
  factory _DocumentListing.fromJson(Map<String, dynamic> json) => _$DocumentListingFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
@override@JsonKey(name: 'created_by_kind') final  String createdByKind;
@override@JsonKey(name: 'open_notes_for_agent') final  int openNotesForAgent;
@override@JsonKey(name: 'open_notes_for_operator') final  int openNotesForOperator;
 final  List<String> _tags;
@override@JsonKey(name: 'tags') List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey(name: 'status') final  String status;
@override@JsonKey(name: 'visibility') final  String visibility;
@override@JsonKey(name: 'current_ver') final  int? currentVer;
@override@JsonKey(name: 'current_version_at') final  DateTime? currentVersionAt;
@override@JsonKey(name: 'created_by_id') final  String? createdById;
@override@JsonKey(name: 'created_by_name') final  String? createdByName;
@override@JsonKey(name: 'current_author_kind') final  String? currentAuthorKind;
@override@JsonKey(name: 'current_author_id') final  String? currentAuthorId;
@override@JsonKey(name: 'current_author_name') final  String? currentAuthorName;
@override@JsonKey(name: 'current_author_client_id') final  String? currentAuthorClientId;
@override@JsonKey(name: 'current_size') final  int? currentSize;
@override@JsonKey(name: 'current_source_sha256') final  String? currentSourceSha256;
@override@JsonKey(name: 'published_ver') final  int? publishedVer;
@override@JsonKey(name: 'published_source_sha256') final  String? publishedSourceSha256;
@override@JsonKey(name: 'current_script_profile') final  String? currentScriptProfile;
@override@JsonKey(name: 'published_script_profile') final  String? publishedScriptProfile;
@override@JsonKey(name: 'last_note_at') final  DateTime? lastNoteAt;
@override@JsonKey(name: 'revoked_at') final  DateTime? revokedAt;
@override@JsonKey(name: 'title') final  String? title;
@override@JsonKey(name: 'description') final  String? description;
@override@JsonKey(name: 'slug') final  String? slug;
@override@JsonKey(name: 'superseded_by') final  String? supersededBy;

/// Create a copy of DocumentListing
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentListingCopyWith<_DocumentListing> get copyWith => __$DocumentListingCopyWithImpl<_DocumentListing>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DocumentListingToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentListing&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.createdByKind, createdByKind) || other.createdByKind == createdByKind)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&const DeepCollectionEquality().equals(other._tags, _tags)&&(identical(other.status, status) || other.status == status)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.currentVer, currentVer) || other.currentVer == currentVer)&&(identical(other.currentVersionAt, currentVersionAt) || other.currentVersionAt == currentVersionAt)&&(identical(other.createdById, createdById) || other.createdById == createdById)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.currentAuthorKind, currentAuthorKind) || other.currentAuthorKind == currentAuthorKind)&&(identical(other.currentAuthorId, currentAuthorId) || other.currentAuthorId == currentAuthorId)&&(identical(other.currentAuthorName, currentAuthorName) || other.currentAuthorName == currentAuthorName)&&(identical(other.currentAuthorClientId, currentAuthorClientId) || other.currentAuthorClientId == currentAuthorClientId)&&(identical(other.currentSize, currentSize) || other.currentSize == currentSize)&&(identical(other.currentSourceSha256, currentSourceSha256) || other.currentSourceSha256 == currentSourceSha256)&&(identical(other.publishedVer, publishedVer) || other.publishedVer == publishedVer)&&(identical(other.publishedSourceSha256, publishedSourceSha256) || other.publishedSourceSha256 == publishedSourceSha256)&&(identical(other.currentScriptProfile, currentScriptProfile) || other.currentScriptProfile == currentScriptProfile)&&(identical(other.publishedScriptProfile, publishedScriptProfile) || other.publishedScriptProfile == publishedScriptProfile)&&(identical(other.lastNoteAt, lastNoteAt) || other.lastNoteAt == lastNoteAt)&&(identical(other.revokedAt, revokedAt) || other.revokedAt == revokedAt)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,publicId,createdAt,updatedAt,createdByKind,openNotesForAgent,openNotesForOperator,const DeepCollectionEquality().hash(_tags),status,visibility,currentVer,currentVersionAt,createdById,createdByName,currentAuthorKind,currentAuthorId,currentAuthorName,currentAuthorClientId,currentSize,currentSourceSha256,publishedVer,publishedSourceSha256,currentScriptProfile,publishedScriptProfile,lastNoteAt,revokedAt,title,description,slug,supersededBy]);

@override
String toString() {
  return 'DocumentListing(publicId: $publicId, createdAt: $createdAt, updatedAt: $updatedAt, createdByKind: $createdByKind, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, tags: $tags, status: $status, visibility: $visibility, currentVer: $currentVer, currentVersionAt: $currentVersionAt, createdById: $createdById, createdByName: $createdByName, currentAuthorKind: $currentAuthorKind, currentAuthorId: $currentAuthorId, currentAuthorName: $currentAuthorName, currentAuthorClientId: $currentAuthorClientId, currentSize: $currentSize, currentSourceSha256: $currentSourceSha256, publishedVer: $publishedVer, publishedSourceSha256: $publishedSourceSha256, currentScriptProfile: $currentScriptProfile, publishedScriptProfile: $publishedScriptProfile, lastNoteAt: $lastNoteAt, revokedAt: $revokedAt, title: $title, description: $description, slug: $slug, supersededBy: $supersededBy)';
}


}

/// @nodoc
abstract mixin class _$DocumentListingCopyWith<$Res> implements $DocumentListingCopyWith<$Res> {
  factory _$DocumentListingCopyWith(_DocumentListing value, $Res Function(_DocumentListing) _then) = __$DocumentListingCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'created_by_kind') String createdByKind,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'status') String status,@JsonKey(name: 'visibility') String visibility,@JsonKey(name: 'current_ver') int? currentVer,@JsonKey(name: 'current_version_at') DateTime? currentVersionAt,@JsonKey(name: 'created_by_id') String? createdById,@JsonKey(name: 'created_by_name') String? createdByName,@JsonKey(name: 'current_author_kind') String? currentAuthorKind,@JsonKey(name: 'current_author_id') String? currentAuthorId,@JsonKey(name: 'current_author_name') String? currentAuthorName,@JsonKey(name: 'current_author_client_id') String? currentAuthorClientId,@JsonKey(name: 'current_size') int? currentSize,@JsonKey(name: 'current_source_sha256') String? currentSourceSha256,@JsonKey(name: 'published_ver') int? publishedVer,@JsonKey(name: 'published_source_sha256') String? publishedSourceSha256,@JsonKey(name: 'current_script_profile') String? currentScriptProfile,@JsonKey(name: 'published_script_profile') String? publishedScriptProfile,@JsonKey(name: 'last_note_at') DateTime? lastNoteAt,@JsonKey(name: 'revoked_at') DateTime? revokedAt,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'superseded_by') String? supersededBy
});




}
/// @nodoc
class __$DocumentListingCopyWithImpl<$Res>
    implements _$DocumentListingCopyWith<$Res> {
  __$DocumentListingCopyWithImpl(this._self, this._then);

  final _DocumentListing _self;
  final $Res Function(_DocumentListing) _then;

/// Create a copy of DocumentListing
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? createdAt = null,Object? updatedAt = null,Object? createdByKind = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? tags = null,Object? status = null,Object? visibility = null,Object? currentVer = freezed,Object? currentVersionAt = freezed,Object? createdById = freezed,Object? createdByName = freezed,Object? currentAuthorKind = freezed,Object? currentAuthorId = freezed,Object? currentAuthorName = freezed,Object? currentAuthorClientId = freezed,Object? currentSize = freezed,Object? currentSourceSha256 = freezed,Object? publishedVer = freezed,Object? publishedSourceSha256 = freezed,Object? currentScriptProfile = freezed,Object? publishedScriptProfile = freezed,Object? lastNoteAt = freezed,Object? revokedAt = freezed,Object? title = freezed,Object? description = freezed,Object? slug = freezed,Object? supersededBy = freezed,}) {
  return _then(_DocumentListing(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByKind: null == createdByKind ? _self.createdByKind : createdByKind // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,currentVer: freezed == currentVer ? _self.currentVer : currentVer // ignore: cast_nullable_to_non_nullable
as int?,currentVersionAt: freezed == currentVersionAt ? _self.currentVersionAt : currentVersionAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdById: freezed == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String?,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorKind: freezed == currentAuthorKind ? _self.currentAuthorKind : currentAuthorKind // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorId: freezed == currentAuthorId ? _self.currentAuthorId : currentAuthorId // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorName: freezed == currentAuthorName ? _self.currentAuthorName : currentAuthorName // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorClientId: freezed == currentAuthorClientId ? _self.currentAuthorClientId : currentAuthorClientId // ignore: cast_nullable_to_non_nullable
as String?,currentSize: freezed == currentSize ? _self.currentSize : currentSize // ignore: cast_nullable_to_non_nullable
as int?,currentSourceSha256: freezed == currentSourceSha256 ? _self.currentSourceSha256 : currentSourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,publishedVer: freezed == publishedVer ? _self.publishedVer : publishedVer // ignore: cast_nullable_to_non_nullable
as int?,publishedSourceSha256: freezed == publishedSourceSha256 ? _self.publishedSourceSha256 : publishedSourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,currentScriptProfile: freezed == currentScriptProfile ? _self.currentScriptProfile : currentScriptProfile // ignore: cast_nullable_to_non_nullable
as String?,publishedScriptProfile: freezed == publishedScriptProfile ? _self.publishedScriptProfile : publishedScriptProfile // ignore: cast_nullable_to_non_nullable
as String?,lastNoteAt: freezed == lastNoteAt ? _self.lastNoteAt : lastNoteAt // ignore: cast_nullable_to_non_nullable
as DateTime?,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$OutboundLink {

@JsonKey(name: 'kind') String get kind;@JsonKey(name: 'value') String get value;@JsonKey(name: 'state') String get state;@JsonKey(name: 'target_public_id') String? get targetPublicId;@JsonKey(name: 'title') String? get title;
/// Create a copy of OutboundLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutboundLinkCopyWith<OutboundLink> get copyWith => _$OutboundLinkCopyWithImpl<OutboundLink>(this as OutboundLink, _$identity);

  /// Serializes this OutboundLink to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutboundLink&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.value, value) || other.value == value)&&(identical(other.state, state) || other.state == state)&&(identical(other.targetPublicId, targetPublicId) || other.targetPublicId == targetPublicId)&&(identical(other.title, title) || other.title == title));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,kind,value,state,targetPublicId,title);

@override
String toString() {
  return 'OutboundLink(kind: $kind, value: $value, state: $state, targetPublicId: $targetPublicId, title: $title)';
}


}

/// @nodoc
abstract mixin class $OutboundLinkCopyWith<$Res>  {
  factory $OutboundLinkCopyWith(OutboundLink value, $Res Function(OutboundLink) _then) = _$OutboundLinkCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'kind') String kind,@JsonKey(name: 'value') String value,@JsonKey(name: 'state') String state,@JsonKey(name: 'target_public_id') String? targetPublicId,@JsonKey(name: 'title') String? title
});




}
/// @nodoc
class _$OutboundLinkCopyWithImpl<$Res>
    implements $OutboundLinkCopyWith<$Res> {
  _$OutboundLinkCopyWithImpl(this._self, this._then);

  final OutboundLink _self;
  final $Res Function(OutboundLink) _then;

/// Create a copy of OutboundLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? value = null,Object? state = null,Object? targetPublicId = freezed,Object? title = freezed,}) {
  return _then(_self.copyWith(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,targetPublicId: freezed == targetPublicId ? _self.targetPublicId : targetPublicId // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OutboundLink].
extension OutboundLinkPatterns on OutboundLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutboundLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutboundLink() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutboundLink value)  $default,){
final _that = this;
switch (_that) {
case _OutboundLink():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutboundLink value)?  $default,){
final _that = this;
switch (_that) {
case _OutboundLink() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'kind')  String kind, @JsonKey(name: 'value')  String value, @JsonKey(name: 'state')  String state, @JsonKey(name: 'target_public_id')  String? targetPublicId, @JsonKey(name: 'title')  String? title)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutboundLink() when $default != null:
return $default(_that.kind,_that.value,_that.state,_that.targetPublicId,_that.title);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'kind')  String kind, @JsonKey(name: 'value')  String value, @JsonKey(name: 'state')  String state, @JsonKey(name: 'target_public_id')  String? targetPublicId, @JsonKey(name: 'title')  String? title)  $default,) {final _that = this;
switch (_that) {
case _OutboundLink():
return $default(_that.kind,_that.value,_that.state,_that.targetPublicId,_that.title);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'kind')  String kind, @JsonKey(name: 'value')  String value, @JsonKey(name: 'state')  String state, @JsonKey(name: 'target_public_id')  String? targetPublicId, @JsonKey(name: 'title')  String? title)?  $default,) {final _that = this;
switch (_that) {
case _OutboundLink() when $default != null:
return $default(_that.kind,_that.value,_that.state,_that.targetPublicId,_that.title);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OutboundLink implements OutboundLink {
  const _OutboundLink({@JsonKey(name: 'kind') required this.kind, @JsonKey(name: 'value') required this.value, @JsonKey(name: 'state') required this.state, @JsonKey(name: 'target_public_id') this.targetPublicId, @JsonKey(name: 'title') this.title});
  factory _OutboundLink.fromJson(Map<String, dynamic> json) => _$OutboundLinkFromJson(json);

@override@JsonKey(name: 'kind') final  String kind;
@override@JsonKey(name: 'value') final  String value;
@override@JsonKey(name: 'state') final  String state;
@override@JsonKey(name: 'target_public_id') final  String? targetPublicId;
@override@JsonKey(name: 'title') final  String? title;

/// Create a copy of OutboundLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutboundLinkCopyWith<_OutboundLink> get copyWith => __$OutboundLinkCopyWithImpl<_OutboundLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OutboundLinkToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutboundLink&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.value, value) || other.value == value)&&(identical(other.state, state) || other.state == state)&&(identical(other.targetPublicId, targetPublicId) || other.targetPublicId == targetPublicId)&&(identical(other.title, title) || other.title == title));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,kind,value,state,targetPublicId,title);

@override
String toString() {
  return 'OutboundLink(kind: $kind, value: $value, state: $state, targetPublicId: $targetPublicId, title: $title)';
}


}

/// @nodoc
abstract mixin class _$OutboundLinkCopyWith<$Res> implements $OutboundLinkCopyWith<$Res> {
  factory _$OutboundLinkCopyWith(_OutboundLink value, $Res Function(_OutboundLink) _then) = __$OutboundLinkCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'kind') String kind,@JsonKey(name: 'value') String value,@JsonKey(name: 'state') String state,@JsonKey(name: 'target_public_id') String? targetPublicId,@JsonKey(name: 'title') String? title
});




}
/// @nodoc
class __$OutboundLinkCopyWithImpl<$Res>
    implements _$OutboundLinkCopyWith<$Res> {
  __$OutboundLinkCopyWithImpl(this._self, this._then);

  final _OutboundLink _self;
  final $Res Function(_OutboundLink) _then;

/// Create a copy of OutboundLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? value = null,Object? state = null,Object? targetPublicId = freezed,Object? title = freezed,}) {
  return _then(_OutboundLink(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,targetPublicId: freezed == targetPublicId ? _self.targetPublicId : targetPublicId // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$HealthzResponse {

@JsonKey(name: 'ok') bool get ok;@JsonKey(name: 'service') String get service;@JsonKey(name: 'sanitizer_version') String get sanitizerVersion;@JsonKey(name: 'storage_cap_bytes') int get storageCapBytes;@JsonKey(name: 'openapi') String get openapi;@JsonKey(name: 'docs') String get docs;@JsonKey(name: 'mcp') String get mcp;@JsonKey(name: 'llms') String get llms;@JsonKey(name: 'cors') HealthzResponseCors get cors;@JsonKey(name: 'content_origin') HealthzResponseContentOrigin get contentOrigin;@JsonKey(name: 'd1') HealthzResponseD1 get d1;@JsonKey(name: 'r2') HealthzResponseR2 get r2;
/// Create a copy of HealthzResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HealthzResponseCopyWith<HealthzResponse> get copyWith => _$HealthzResponseCopyWithImpl<HealthzResponse>(this as HealthzResponse, _$identity);

  /// Serializes this HealthzResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HealthzResponse&&(identical(other.ok, ok) || other.ok == ok)&&(identical(other.service, service) || other.service == service)&&(identical(other.sanitizerVersion, sanitizerVersion) || other.sanitizerVersion == sanitizerVersion)&&(identical(other.storageCapBytes, storageCapBytes) || other.storageCapBytes == storageCapBytes)&&(identical(other.openapi, openapi) || other.openapi == openapi)&&(identical(other.docs, docs) || other.docs == docs)&&(identical(other.mcp, mcp) || other.mcp == mcp)&&(identical(other.llms, llms) || other.llms == llms)&&(identical(other.cors, cors) || other.cors == cors)&&(identical(other.contentOrigin, contentOrigin) || other.contentOrigin == contentOrigin)&&(identical(other.d1, d1) || other.d1 == d1)&&(identical(other.r2, r2) || other.r2 == r2));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ok,service,sanitizerVersion,storageCapBytes,openapi,docs,mcp,llms,cors,contentOrigin,d1,r2);

@override
String toString() {
  return 'HealthzResponse(ok: $ok, service: $service, sanitizerVersion: $sanitizerVersion, storageCapBytes: $storageCapBytes, openapi: $openapi, docs: $docs, mcp: $mcp, llms: $llms, cors: $cors, contentOrigin: $contentOrigin, d1: $d1, r2: $r2)';
}


}

/// @nodoc
abstract mixin class $HealthzResponseCopyWith<$Res>  {
  factory $HealthzResponseCopyWith(HealthzResponse value, $Res Function(HealthzResponse) _then) = _$HealthzResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'ok') bool ok,@JsonKey(name: 'service') String service,@JsonKey(name: 'sanitizer_version') String sanitizerVersion,@JsonKey(name: 'storage_cap_bytes') int storageCapBytes,@JsonKey(name: 'openapi') String openapi,@JsonKey(name: 'docs') String docs,@JsonKey(name: 'mcp') String mcp,@JsonKey(name: 'llms') String llms,@JsonKey(name: 'cors') HealthzResponseCors cors,@JsonKey(name: 'content_origin') HealthzResponseContentOrigin contentOrigin,@JsonKey(name: 'd1') HealthzResponseD1 d1,@JsonKey(name: 'r2') HealthzResponseR2 r2
});


$HealthzResponseCorsCopyWith<$Res> get cors;$HealthzResponseContentOriginCopyWith<$Res> get contentOrigin;$HealthzResponseD1CopyWith<$Res> get d1;$HealthzResponseR2CopyWith<$Res> get r2;

}
/// @nodoc
class _$HealthzResponseCopyWithImpl<$Res>
    implements $HealthzResponseCopyWith<$Res> {
  _$HealthzResponseCopyWithImpl(this._self, this._then);

  final HealthzResponse _self;
  final $Res Function(HealthzResponse) _then;

/// Create a copy of HealthzResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ok = null,Object? service = null,Object? sanitizerVersion = null,Object? storageCapBytes = null,Object? openapi = null,Object? docs = null,Object? mcp = null,Object? llms = null,Object? cors = null,Object? contentOrigin = null,Object? d1 = null,Object? r2 = null,}) {
  return _then(_self.copyWith(
ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as String,sanitizerVersion: null == sanitizerVersion ? _self.sanitizerVersion : sanitizerVersion // ignore: cast_nullable_to_non_nullable
as String,storageCapBytes: null == storageCapBytes ? _self.storageCapBytes : storageCapBytes // ignore: cast_nullable_to_non_nullable
as int,openapi: null == openapi ? _self.openapi : openapi // ignore: cast_nullable_to_non_nullable
as String,docs: null == docs ? _self.docs : docs // ignore: cast_nullable_to_non_nullable
as String,mcp: null == mcp ? _self.mcp : mcp // ignore: cast_nullable_to_non_nullable
as String,llms: null == llms ? _self.llms : llms // ignore: cast_nullable_to_non_nullable
as String,cors: null == cors ? _self.cors : cors // ignore: cast_nullable_to_non_nullable
as HealthzResponseCors,contentOrigin: null == contentOrigin ? _self.contentOrigin : contentOrigin // ignore: cast_nullable_to_non_nullable
as HealthzResponseContentOrigin,d1: null == d1 ? _self.d1 : d1 // ignore: cast_nullable_to_non_nullable
as HealthzResponseD1,r2: null == r2 ? _self.r2 : r2 // ignore: cast_nullable_to_non_nullable
as HealthzResponseR2,
  ));
}
/// Create a copy of HealthzResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HealthzResponseCorsCopyWith<$Res> get cors {
  
  return $HealthzResponseCorsCopyWith<$Res>(_self.cors, (value) {
    return _then(_self.copyWith(cors: value));
  });
}/// Create a copy of HealthzResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HealthzResponseContentOriginCopyWith<$Res> get contentOrigin {
  
  return $HealthzResponseContentOriginCopyWith<$Res>(_self.contentOrigin, (value) {
    return _then(_self.copyWith(contentOrigin: value));
  });
}/// Create a copy of HealthzResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HealthzResponseD1CopyWith<$Res> get d1 {
  
  return $HealthzResponseD1CopyWith<$Res>(_self.d1, (value) {
    return _then(_self.copyWith(d1: value));
  });
}/// Create a copy of HealthzResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HealthzResponseR2CopyWith<$Res> get r2 {
  
  return $HealthzResponseR2CopyWith<$Res>(_self.r2, (value) {
    return _then(_self.copyWith(r2: value));
  });
}
}


/// Adds pattern-matching-related methods to [HealthzResponse].
extension HealthzResponsePatterns on HealthzResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HealthzResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HealthzResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HealthzResponse value)  $default,){
final _that = this;
switch (_that) {
case _HealthzResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HealthzResponse value)?  $default,){
final _that = this;
switch (_that) {
case _HealthzResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'ok')  bool ok, @JsonKey(name: 'service')  String service, @JsonKey(name: 'sanitizer_version')  String sanitizerVersion, @JsonKey(name: 'storage_cap_bytes')  int storageCapBytes, @JsonKey(name: 'openapi')  String openapi, @JsonKey(name: 'docs')  String docs, @JsonKey(name: 'mcp')  String mcp, @JsonKey(name: 'llms')  String llms, @JsonKey(name: 'cors')  HealthzResponseCors cors, @JsonKey(name: 'content_origin')  HealthzResponseContentOrigin contentOrigin, @JsonKey(name: 'd1')  HealthzResponseD1 d1, @JsonKey(name: 'r2')  HealthzResponseR2 r2)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HealthzResponse() when $default != null:
return $default(_that.ok,_that.service,_that.sanitizerVersion,_that.storageCapBytes,_that.openapi,_that.docs,_that.mcp,_that.llms,_that.cors,_that.contentOrigin,_that.d1,_that.r2);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'ok')  bool ok, @JsonKey(name: 'service')  String service, @JsonKey(name: 'sanitizer_version')  String sanitizerVersion, @JsonKey(name: 'storage_cap_bytes')  int storageCapBytes, @JsonKey(name: 'openapi')  String openapi, @JsonKey(name: 'docs')  String docs, @JsonKey(name: 'mcp')  String mcp, @JsonKey(name: 'llms')  String llms, @JsonKey(name: 'cors')  HealthzResponseCors cors, @JsonKey(name: 'content_origin')  HealthzResponseContentOrigin contentOrigin, @JsonKey(name: 'd1')  HealthzResponseD1 d1, @JsonKey(name: 'r2')  HealthzResponseR2 r2)  $default,) {final _that = this;
switch (_that) {
case _HealthzResponse():
return $default(_that.ok,_that.service,_that.sanitizerVersion,_that.storageCapBytes,_that.openapi,_that.docs,_that.mcp,_that.llms,_that.cors,_that.contentOrigin,_that.d1,_that.r2);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'ok')  bool ok, @JsonKey(name: 'service')  String service, @JsonKey(name: 'sanitizer_version')  String sanitizerVersion, @JsonKey(name: 'storage_cap_bytes')  int storageCapBytes, @JsonKey(name: 'openapi')  String openapi, @JsonKey(name: 'docs')  String docs, @JsonKey(name: 'mcp')  String mcp, @JsonKey(name: 'llms')  String llms, @JsonKey(name: 'cors')  HealthzResponseCors cors, @JsonKey(name: 'content_origin')  HealthzResponseContentOrigin contentOrigin, @JsonKey(name: 'd1')  HealthzResponseD1 d1, @JsonKey(name: 'r2')  HealthzResponseR2 r2)?  $default,) {final _that = this;
switch (_that) {
case _HealthzResponse() when $default != null:
return $default(_that.ok,_that.service,_that.sanitizerVersion,_that.storageCapBytes,_that.openapi,_that.docs,_that.mcp,_that.llms,_that.cors,_that.contentOrigin,_that.d1,_that.r2);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HealthzResponse implements HealthzResponse {
  const _HealthzResponse({@JsonKey(name: 'ok') required this.ok, @JsonKey(name: 'service') required this.service, @JsonKey(name: 'sanitizer_version') required this.sanitizerVersion, @JsonKey(name: 'storage_cap_bytes') required this.storageCapBytes, @JsonKey(name: 'openapi') required this.openapi, @JsonKey(name: 'docs') required this.docs, @JsonKey(name: 'mcp') required this.mcp, @JsonKey(name: 'llms') required this.llms, @JsonKey(name: 'cors') required this.cors, @JsonKey(name: 'content_origin') required this.contentOrigin, @JsonKey(name: 'd1') required this.d1, @JsonKey(name: 'r2') required this.r2});
  factory _HealthzResponse.fromJson(Map<String, dynamic> json) => _$HealthzResponseFromJson(json);

@override@JsonKey(name: 'ok') final  bool ok;
@override@JsonKey(name: 'service') final  String service;
@override@JsonKey(name: 'sanitizer_version') final  String sanitizerVersion;
@override@JsonKey(name: 'storage_cap_bytes') final  int storageCapBytes;
@override@JsonKey(name: 'openapi') final  String openapi;
@override@JsonKey(name: 'docs') final  String docs;
@override@JsonKey(name: 'mcp') final  String mcp;
@override@JsonKey(name: 'llms') final  String llms;
@override@JsonKey(name: 'cors') final  HealthzResponseCors cors;
@override@JsonKey(name: 'content_origin') final  HealthzResponseContentOrigin contentOrigin;
@override@JsonKey(name: 'd1') final  HealthzResponseD1 d1;
@override@JsonKey(name: 'r2') final  HealthzResponseR2 r2;

/// Create a copy of HealthzResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HealthzResponseCopyWith<_HealthzResponse> get copyWith => __$HealthzResponseCopyWithImpl<_HealthzResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HealthzResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HealthzResponse&&(identical(other.ok, ok) || other.ok == ok)&&(identical(other.service, service) || other.service == service)&&(identical(other.sanitizerVersion, sanitizerVersion) || other.sanitizerVersion == sanitizerVersion)&&(identical(other.storageCapBytes, storageCapBytes) || other.storageCapBytes == storageCapBytes)&&(identical(other.openapi, openapi) || other.openapi == openapi)&&(identical(other.docs, docs) || other.docs == docs)&&(identical(other.mcp, mcp) || other.mcp == mcp)&&(identical(other.llms, llms) || other.llms == llms)&&(identical(other.cors, cors) || other.cors == cors)&&(identical(other.contentOrigin, contentOrigin) || other.contentOrigin == contentOrigin)&&(identical(other.d1, d1) || other.d1 == d1)&&(identical(other.r2, r2) || other.r2 == r2));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ok,service,sanitizerVersion,storageCapBytes,openapi,docs,mcp,llms,cors,contentOrigin,d1,r2);

@override
String toString() {
  return 'HealthzResponse(ok: $ok, service: $service, sanitizerVersion: $sanitizerVersion, storageCapBytes: $storageCapBytes, openapi: $openapi, docs: $docs, mcp: $mcp, llms: $llms, cors: $cors, contentOrigin: $contentOrigin, d1: $d1, r2: $r2)';
}


}

/// @nodoc
abstract mixin class _$HealthzResponseCopyWith<$Res> implements $HealthzResponseCopyWith<$Res> {
  factory _$HealthzResponseCopyWith(_HealthzResponse value, $Res Function(_HealthzResponse) _then) = __$HealthzResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'ok') bool ok,@JsonKey(name: 'service') String service,@JsonKey(name: 'sanitizer_version') String sanitizerVersion,@JsonKey(name: 'storage_cap_bytes') int storageCapBytes,@JsonKey(name: 'openapi') String openapi,@JsonKey(name: 'docs') String docs,@JsonKey(name: 'mcp') String mcp,@JsonKey(name: 'llms') String llms,@JsonKey(name: 'cors') HealthzResponseCors cors,@JsonKey(name: 'content_origin') HealthzResponseContentOrigin contentOrigin,@JsonKey(name: 'd1') HealthzResponseD1 d1,@JsonKey(name: 'r2') HealthzResponseR2 r2
});


@override $HealthzResponseCorsCopyWith<$Res> get cors;@override $HealthzResponseContentOriginCopyWith<$Res> get contentOrigin;@override $HealthzResponseD1CopyWith<$Res> get d1;@override $HealthzResponseR2CopyWith<$Res> get r2;

}
/// @nodoc
class __$HealthzResponseCopyWithImpl<$Res>
    implements _$HealthzResponseCopyWith<$Res> {
  __$HealthzResponseCopyWithImpl(this._self, this._then);

  final _HealthzResponse _self;
  final $Res Function(_HealthzResponse) _then;

/// Create a copy of HealthzResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ok = null,Object? service = null,Object? sanitizerVersion = null,Object? storageCapBytes = null,Object? openapi = null,Object? docs = null,Object? mcp = null,Object? llms = null,Object? cors = null,Object? contentOrigin = null,Object? d1 = null,Object? r2 = null,}) {
  return _then(_HealthzResponse(
ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as String,sanitizerVersion: null == sanitizerVersion ? _self.sanitizerVersion : sanitizerVersion // ignore: cast_nullable_to_non_nullable
as String,storageCapBytes: null == storageCapBytes ? _self.storageCapBytes : storageCapBytes // ignore: cast_nullable_to_non_nullable
as int,openapi: null == openapi ? _self.openapi : openapi // ignore: cast_nullable_to_non_nullable
as String,docs: null == docs ? _self.docs : docs // ignore: cast_nullable_to_non_nullable
as String,mcp: null == mcp ? _self.mcp : mcp // ignore: cast_nullable_to_non_nullable
as String,llms: null == llms ? _self.llms : llms // ignore: cast_nullable_to_non_nullable
as String,cors: null == cors ? _self.cors : cors // ignore: cast_nullable_to_non_nullable
as HealthzResponseCors,contentOrigin: null == contentOrigin ? _self.contentOrigin : contentOrigin // ignore: cast_nullable_to_non_nullable
as HealthzResponseContentOrigin,d1: null == d1 ? _self.d1 : d1 // ignore: cast_nullable_to_non_nullable
as HealthzResponseD1,r2: null == r2 ? _self.r2 : r2 // ignore: cast_nullable_to_non_nullable
as HealthzResponseR2,
  ));
}

/// Create a copy of HealthzResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HealthzResponseCorsCopyWith<$Res> get cors {
  
  return $HealthzResponseCorsCopyWith<$Res>(_self.cors, (value) {
    return _then(_self.copyWith(cors: value));
  });
}/// Create a copy of HealthzResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HealthzResponseContentOriginCopyWith<$Res> get contentOrigin {
  
  return $HealthzResponseContentOriginCopyWith<$Res>(_self.contentOrigin, (value) {
    return _then(_self.copyWith(contentOrigin: value));
  });
}/// Create a copy of HealthzResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HealthzResponseD1CopyWith<$Res> get d1 {
  
  return $HealthzResponseD1CopyWith<$Res>(_self.d1, (value) {
    return _then(_self.copyWith(d1: value));
  });
}/// Create a copy of HealthzResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HealthzResponseR2CopyWith<$Res> get r2 {
  
  return $HealthzResponseR2CopyWith<$Res>(_self.r2, (value) {
    return _then(_self.copyWith(r2: value));
  });
}
}


/// @nodoc
mixin _$HealthzResponseCors {

@JsonKey(name: 'enabled') bool get enabled;@JsonKey(name: 'allowed_origin_count') int get allowedOriginCount;@JsonKey(name: 'request_origin_allowed') bool get requestOriginAllowed;@JsonKey(name: 'request_origin') String? get requestOrigin;
/// Create a copy of HealthzResponseCors
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HealthzResponseCorsCopyWith<HealthzResponseCors> get copyWith => _$HealthzResponseCorsCopyWithImpl<HealthzResponseCors>(this as HealthzResponseCors, _$identity);

  /// Serializes this HealthzResponseCors to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HealthzResponseCors&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.allowedOriginCount, allowedOriginCount) || other.allowedOriginCount == allowedOriginCount)&&(identical(other.requestOriginAllowed, requestOriginAllowed) || other.requestOriginAllowed == requestOriginAllowed)&&(identical(other.requestOrigin, requestOrigin) || other.requestOrigin == requestOrigin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,enabled,allowedOriginCount,requestOriginAllowed,requestOrigin);

@override
String toString() {
  return 'HealthzResponseCors(enabled: $enabled, allowedOriginCount: $allowedOriginCount, requestOriginAllowed: $requestOriginAllowed, requestOrigin: $requestOrigin)';
}


}

/// @nodoc
abstract mixin class $HealthzResponseCorsCopyWith<$Res>  {
  factory $HealthzResponseCorsCopyWith(HealthzResponseCors value, $Res Function(HealthzResponseCors) _then) = _$HealthzResponseCorsCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'enabled') bool enabled,@JsonKey(name: 'allowed_origin_count') int allowedOriginCount,@JsonKey(name: 'request_origin_allowed') bool requestOriginAllowed,@JsonKey(name: 'request_origin') String? requestOrigin
});




}
/// @nodoc
class _$HealthzResponseCorsCopyWithImpl<$Res>
    implements $HealthzResponseCorsCopyWith<$Res> {
  _$HealthzResponseCorsCopyWithImpl(this._self, this._then);

  final HealthzResponseCors _self;
  final $Res Function(HealthzResponseCors) _then;

/// Create a copy of HealthzResponseCors
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? allowedOriginCount = null,Object? requestOriginAllowed = null,Object? requestOrigin = freezed,}) {
  return _then(_self.copyWith(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,allowedOriginCount: null == allowedOriginCount ? _self.allowedOriginCount : allowedOriginCount // ignore: cast_nullable_to_non_nullable
as int,requestOriginAllowed: null == requestOriginAllowed ? _self.requestOriginAllowed : requestOriginAllowed // ignore: cast_nullable_to_non_nullable
as bool,requestOrigin: freezed == requestOrigin ? _self.requestOrigin : requestOrigin // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HealthzResponseCors].
extension HealthzResponseCorsPatterns on HealthzResponseCors {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HealthzResponseCors value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HealthzResponseCors() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HealthzResponseCors value)  $default,){
final _that = this;
switch (_that) {
case _HealthzResponseCors():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HealthzResponseCors value)?  $default,){
final _that = this;
switch (_that) {
case _HealthzResponseCors() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'enabled')  bool enabled, @JsonKey(name: 'allowed_origin_count')  int allowedOriginCount, @JsonKey(name: 'request_origin_allowed')  bool requestOriginAllowed, @JsonKey(name: 'request_origin')  String? requestOrigin)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HealthzResponseCors() when $default != null:
return $default(_that.enabled,_that.allowedOriginCount,_that.requestOriginAllowed,_that.requestOrigin);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'enabled')  bool enabled, @JsonKey(name: 'allowed_origin_count')  int allowedOriginCount, @JsonKey(name: 'request_origin_allowed')  bool requestOriginAllowed, @JsonKey(name: 'request_origin')  String? requestOrigin)  $default,) {final _that = this;
switch (_that) {
case _HealthzResponseCors():
return $default(_that.enabled,_that.allowedOriginCount,_that.requestOriginAllowed,_that.requestOrigin);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'enabled')  bool enabled, @JsonKey(name: 'allowed_origin_count')  int allowedOriginCount, @JsonKey(name: 'request_origin_allowed')  bool requestOriginAllowed, @JsonKey(name: 'request_origin')  String? requestOrigin)?  $default,) {final _that = this;
switch (_that) {
case _HealthzResponseCors() when $default != null:
return $default(_that.enabled,_that.allowedOriginCount,_that.requestOriginAllowed,_that.requestOrigin);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HealthzResponseCors implements HealthzResponseCors {
  const _HealthzResponseCors({@JsonKey(name: 'enabled') required this.enabled, @JsonKey(name: 'allowed_origin_count') required this.allowedOriginCount, @JsonKey(name: 'request_origin_allowed') required this.requestOriginAllowed, @JsonKey(name: 'request_origin') this.requestOrigin});
  factory _HealthzResponseCors.fromJson(Map<String, dynamic> json) => _$HealthzResponseCorsFromJson(json);

@override@JsonKey(name: 'enabled') final  bool enabled;
@override@JsonKey(name: 'allowed_origin_count') final  int allowedOriginCount;
@override@JsonKey(name: 'request_origin_allowed') final  bool requestOriginAllowed;
@override@JsonKey(name: 'request_origin') final  String? requestOrigin;

/// Create a copy of HealthzResponseCors
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HealthzResponseCorsCopyWith<_HealthzResponseCors> get copyWith => __$HealthzResponseCorsCopyWithImpl<_HealthzResponseCors>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HealthzResponseCorsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HealthzResponseCors&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.allowedOriginCount, allowedOriginCount) || other.allowedOriginCount == allowedOriginCount)&&(identical(other.requestOriginAllowed, requestOriginAllowed) || other.requestOriginAllowed == requestOriginAllowed)&&(identical(other.requestOrigin, requestOrigin) || other.requestOrigin == requestOrigin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,enabled,allowedOriginCount,requestOriginAllowed,requestOrigin);

@override
String toString() {
  return 'HealthzResponseCors(enabled: $enabled, allowedOriginCount: $allowedOriginCount, requestOriginAllowed: $requestOriginAllowed, requestOrigin: $requestOrigin)';
}


}

/// @nodoc
abstract mixin class _$HealthzResponseCorsCopyWith<$Res> implements $HealthzResponseCorsCopyWith<$Res> {
  factory _$HealthzResponseCorsCopyWith(_HealthzResponseCors value, $Res Function(_HealthzResponseCors) _then) = __$HealthzResponseCorsCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'enabled') bool enabled,@JsonKey(name: 'allowed_origin_count') int allowedOriginCount,@JsonKey(name: 'request_origin_allowed') bool requestOriginAllowed,@JsonKey(name: 'request_origin') String? requestOrigin
});




}
/// @nodoc
class __$HealthzResponseCorsCopyWithImpl<$Res>
    implements _$HealthzResponseCorsCopyWith<$Res> {
  __$HealthzResponseCorsCopyWithImpl(this._self, this._then);

  final _HealthzResponseCors _self;
  final $Res Function(_HealthzResponseCors) _then;

/// Create a copy of HealthzResponseCors
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? allowedOriginCount = null,Object? requestOriginAllowed = null,Object? requestOrigin = freezed,}) {
  return _then(_HealthzResponseCors(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,allowedOriginCount: null == allowedOriginCount ? _self.allowedOriginCount : allowedOriginCount // ignore: cast_nullable_to_non_nullable
as int,requestOriginAllowed: null == requestOriginAllowed ? _self.requestOriginAllowed : requestOriginAllowed // ignore: cast_nullable_to_non_nullable
as bool,requestOrigin: freezed == requestOrigin ? _self.requestOrigin : requestOrigin // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$HealthzResponseContentOrigin {

@JsonKey(name: 'mode') String get mode;@JsonKey(name: 'document_scripts') bool get documentScripts;@JsonKey(name: 'reason') String? get reason;@JsonKey(name: 'app_origin') String? get appOrigin;@JsonKey(name: 'content_origin') String? get contentOrigin;
/// Create a copy of HealthzResponseContentOrigin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HealthzResponseContentOriginCopyWith<HealthzResponseContentOrigin> get copyWith => _$HealthzResponseContentOriginCopyWithImpl<HealthzResponseContentOrigin>(this as HealthzResponseContentOrigin, _$identity);

  /// Serializes this HealthzResponseContentOrigin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HealthzResponseContentOrigin&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.documentScripts, documentScripts) || other.documentScripts == documentScripts)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.appOrigin, appOrigin) || other.appOrigin == appOrigin)&&(identical(other.contentOrigin, contentOrigin) || other.contentOrigin == contentOrigin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,documentScripts,reason,appOrigin,contentOrigin);

@override
String toString() {
  return 'HealthzResponseContentOrigin(mode: $mode, documentScripts: $documentScripts, reason: $reason, appOrigin: $appOrigin, contentOrigin: $contentOrigin)';
}


}

/// @nodoc
abstract mixin class $HealthzResponseContentOriginCopyWith<$Res>  {
  factory $HealthzResponseContentOriginCopyWith(HealthzResponseContentOrigin value, $Res Function(HealthzResponseContentOrigin) _then) = _$HealthzResponseContentOriginCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'mode') String mode,@JsonKey(name: 'document_scripts') bool documentScripts,@JsonKey(name: 'reason') String? reason,@JsonKey(name: 'app_origin') String? appOrigin,@JsonKey(name: 'content_origin') String? contentOrigin
});




}
/// @nodoc
class _$HealthzResponseContentOriginCopyWithImpl<$Res>
    implements $HealthzResponseContentOriginCopyWith<$Res> {
  _$HealthzResponseContentOriginCopyWithImpl(this._self, this._then);

  final HealthzResponseContentOrigin _self;
  final $Res Function(HealthzResponseContentOrigin) _then;

/// Create a copy of HealthzResponseContentOrigin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? documentScripts = null,Object? reason = freezed,Object? appOrigin = freezed,Object? contentOrigin = freezed,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,documentScripts: null == documentScripts ? _self.documentScripts : documentScripts // ignore: cast_nullable_to_non_nullable
as bool,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,appOrigin: freezed == appOrigin ? _self.appOrigin : appOrigin // ignore: cast_nullable_to_non_nullable
as String?,contentOrigin: freezed == contentOrigin ? _self.contentOrigin : contentOrigin // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HealthzResponseContentOrigin].
extension HealthzResponseContentOriginPatterns on HealthzResponseContentOrigin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HealthzResponseContentOrigin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HealthzResponseContentOrigin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HealthzResponseContentOrigin value)  $default,){
final _that = this;
switch (_that) {
case _HealthzResponseContentOrigin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HealthzResponseContentOrigin value)?  $default,){
final _that = this;
switch (_that) {
case _HealthzResponseContentOrigin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'document_scripts')  bool documentScripts, @JsonKey(name: 'reason')  String? reason, @JsonKey(name: 'app_origin')  String? appOrigin, @JsonKey(name: 'content_origin')  String? contentOrigin)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HealthzResponseContentOrigin() when $default != null:
return $default(_that.mode,_that.documentScripts,_that.reason,_that.appOrigin,_that.contentOrigin);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'document_scripts')  bool documentScripts, @JsonKey(name: 'reason')  String? reason, @JsonKey(name: 'app_origin')  String? appOrigin, @JsonKey(name: 'content_origin')  String? contentOrigin)  $default,) {final _that = this;
switch (_that) {
case _HealthzResponseContentOrigin():
return $default(_that.mode,_that.documentScripts,_that.reason,_that.appOrigin,_that.contentOrigin);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'document_scripts')  bool documentScripts, @JsonKey(name: 'reason')  String? reason, @JsonKey(name: 'app_origin')  String? appOrigin, @JsonKey(name: 'content_origin')  String? contentOrigin)?  $default,) {final _that = this;
switch (_that) {
case _HealthzResponseContentOrigin() when $default != null:
return $default(_that.mode,_that.documentScripts,_that.reason,_that.appOrigin,_that.contentOrigin);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HealthzResponseContentOrigin implements HealthzResponseContentOrigin {
  const _HealthzResponseContentOrigin({@JsonKey(name: 'mode') required this.mode, @JsonKey(name: 'document_scripts') required this.documentScripts, @JsonKey(name: 'reason') this.reason, @JsonKey(name: 'app_origin') this.appOrigin, @JsonKey(name: 'content_origin') this.contentOrigin});
  factory _HealthzResponseContentOrigin.fromJson(Map<String, dynamic> json) => _$HealthzResponseContentOriginFromJson(json);

@override@JsonKey(name: 'mode') final  String mode;
@override@JsonKey(name: 'document_scripts') final  bool documentScripts;
@override@JsonKey(name: 'reason') final  String? reason;
@override@JsonKey(name: 'app_origin') final  String? appOrigin;
@override@JsonKey(name: 'content_origin') final  String? contentOrigin;

/// Create a copy of HealthzResponseContentOrigin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HealthzResponseContentOriginCopyWith<_HealthzResponseContentOrigin> get copyWith => __$HealthzResponseContentOriginCopyWithImpl<_HealthzResponseContentOrigin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HealthzResponseContentOriginToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HealthzResponseContentOrigin&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.documentScripts, documentScripts) || other.documentScripts == documentScripts)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.appOrigin, appOrigin) || other.appOrigin == appOrigin)&&(identical(other.contentOrigin, contentOrigin) || other.contentOrigin == contentOrigin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,documentScripts,reason,appOrigin,contentOrigin);

@override
String toString() {
  return 'HealthzResponseContentOrigin(mode: $mode, documentScripts: $documentScripts, reason: $reason, appOrigin: $appOrigin, contentOrigin: $contentOrigin)';
}


}

/// @nodoc
abstract mixin class _$HealthzResponseContentOriginCopyWith<$Res> implements $HealthzResponseContentOriginCopyWith<$Res> {
  factory _$HealthzResponseContentOriginCopyWith(_HealthzResponseContentOrigin value, $Res Function(_HealthzResponseContentOrigin) _then) = __$HealthzResponseContentOriginCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'mode') String mode,@JsonKey(name: 'document_scripts') bool documentScripts,@JsonKey(name: 'reason') String? reason,@JsonKey(name: 'app_origin') String? appOrigin,@JsonKey(name: 'content_origin') String? contentOrigin
});




}
/// @nodoc
class __$HealthzResponseContentOriginCopyWithImpl<$Res>
    implements _$HealthzResponseContentOriginCopyWith<$Res> {
  __$HealthzResponseContentOriginCopyWithImpl(this._self, this._then);

  final _HealthzResponseContentOrigin _self;
  final $Res Function(_HealthzResponseContentOrigin) _then;

/// Create a copy of HealthzResponseContentOrigin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? documentScripts = null,Object? reason = freezed,Object? appOrigin = freezed,Object? contentOrigin = freezed,}) {
  return _then(_HealthzResponseContentOrigin(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,documentScripts: null == documentScripts ? _self.documentScripts : documentScripts // ignore: cast_nullable_to_non_nullable
as bool,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,appOrigin: freezed == appOrigin ? _self.appOrigin : appOrigin // ignore: cast_nullable_to_non_nullable
as String?,contentOrigin: freezed == contentOrigin ? _self.contentOrigin : contentOrigin // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$HealthzResponseD1 {

@JsonKey(name: 'documents') int? get documents;@JsonKey(name: 'agents') int? get agents;
/// Create a copy of HealthzResponseD1
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HealthzResponseD1CopyWith<HealthzResponseD1> get copyWith => _$HealthzResponseD1CopyWithImpl<HealthzResponseD1>(this as HealthzResponseD1, _$identity);

  /// Serializes this HealthzResponseD1 to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HealthzResponseD1&&(identical(other.documents, documents) || other.documents == documents)&&(identical(other.agents, agents) || other.agents == agents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,documents,agents);

@override
String toString() {
  return 'HealthzResponseD1(documents: $documents, agents: $agents)';
}


}

/// @nodoc
abstract mixin class $HealthzResponseD1CopyWith<$Res>  {
  factory $HealthzResponseD1CopyWith(HealthzResponseD1 value, $Res Function(HealthzResponseD1) _then) = _$HealthzResponseD1CopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'documents') int? documents,@JsonKey(name: 'agents') int? agents
});




}
/// @nodoc
class _$HealthzResponseD1CopyWithImpl<$Res>
    implements $HealthzResponseD1CopyWith<$Res> {
  _$HealthzResponseD1CopyWithImpl(this._self, this._then);

  final HealthzResponseD1 _self;
  final $Res Function(HealthzResponseD1) _then;

/// Create a copy of HealthzResponseD1
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? documents = freezed,Object? agents = freezed,}) {
  return _then(_self.copyWith(
documents: freezed == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as int?,agents: freezed == agents ? _self.agents : agents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [HealthzResponseD1].
extension HealthzResponseD1Patterns on HealthzResponseD1 {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HealthzResponseD1 value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HealthzResponseD1() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HealthzResponseD1 value)  $default,){
final _that = this;
switch (_that) {
case _HealthzResponseD1():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HealthzResponseD1 value)?  $default,){
final _that = this;
switch (_that) {
case _HealthzResponseD1() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'documents')  int? documents, @JsonKey(name: 'agents')  int? agents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HealthzResponseD1() when $default != null:
return $default(_that.documents,_that.agents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'documents')  int? documents, @JsonKey(name: 'agents')  int? agents)  $default,) {final _that = this;
switch (_that) {
case _HealthzResponseD1():
return $default(_that.documents,_that.agents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'documents')  int? documents, @JsonKey(name: 'agents')  int? agents)?  $default,) {final _that = this;
switch (_that) {
case _HealthzResponseD1() when $default != null:
return $default(_that.documents,_that.agents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HealthzResponseD1 implements HealthzResponseD1 {
  const _HealthzResponseD1({@JsonKey(name: 'documents') this.documents, @JsonKey(name: 'agents') this.agents});
  factory _HealthzResponseD1.fromJson(Map<String, dynamic> json) => _$HealthzResponseD1FromJson(json);

@override@JsonKey(name: 'documents') final  int? documents;
@override@JsonKey(name: 'agents') final  int? agents;

/// Create a copy of HealthzResponseD1
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HealthzResponseD1CopyWith<_HealthzResponseD1> get copyWith => __$HealthzResponseD1CopyWithImpl<_HealthzResponseD1>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HealthzResponseD1ToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HealthzResponseD1&&(identical(other.documents, documents) || other.documents == documents)&&(identical(other.agents, agents) || other.agents == agents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,documents,agents);

@override
String toString() {
  return 'HealthzResponseD1(documents: $documents, agents: $agents)';
}


}

/// @nodoc
abstract mixin class _$HealthzResponseD1CopyWith<$Res> implements $HealthzResponseD1CopyWith<$Res> {
  factory _$HealthzResponseD1CopyWith(_HealthzResponseD1 value, $Res Function(_HealthzResponseD1) _then) = __$HealthzResponseD1CopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'documents') int? documents,@JsonKey(name: 'agents') int? agents
});




}
/// @nodoc
class __$HealthzResponseD1CopyWithImpl<$Res>
    implements _$HealthzResponseD1CopyWith<$Res> {
  __$HealthzResponseD1CopyWithImpl(this._self, this._then);

  final _HealthzResponseD1 _self;
  final $Res Function(_HealthzResponseD1) _then;

/// Create a copy of HealthzResponseD1
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? documents = freezed,Object? agents = freezed,}) {
  return _then(_HealthzResponseD1(
documents: freezed == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as int?,agents: freezed == agents ? _self.agents : agents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$HealthzResponseR2 {

@JsonKey(name: 'bucket_reachable') bool get bucketReachable;@JsonKey(name: 'sample_object_count') int get sampleObjectCount;
/// Create a copy of HealthzResponseR2
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HealthzResponseR2CopyWith<HealthzResponseR2> get copyWith => _$HealthzResponseR2CopyWithImpl<HealthzResponseR2>(this as HealthzResponseR2, _$identity);

  /// Serializes this HealthzResponseR2 to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HealthzResponseR2&&(identical(other.bucketReachable, bucketReachable) || other.bucketReachable == bucketReachable)&&(identical(other.sampleObjectCount, sampleObjectCount) || other.sampleObjectCount == sampleObjectCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bucketReachable,sampleObjectCount);

@override
String toString() {
  return 'HealthzResponseR2(bucketReachable: $bucketReachable, sampleObjectCount: $sampleObjectCount)';
}


}

/// @nodoc
abstract mixin class $HealthzResponseR2CopyWith<$Res>  {
  factory $HealthzResponseR2CopyWith(HealthzResponseR2 value, $Res Function(HealthzResponseR2) _then) = _$HealthzResponseR2CopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'bucket_reachable') bool bucketReachable,@JsonKey(name: 'sample_object_count') int sampleObjectCount
});




}
/// @nodoc
class _$HealthzResponseR2CopyWithImpl<$Res>
    implements $HealthzResponseR2CopyWith<$Res> {
  _$HealthzResponseR2CopyWithImpl(this._self, this._then);

  final HealthzResponseR2 _self;
  final $Res Function(HealthzResponseR2) _then;

/// Create a copy of HealthzResponseR2
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bucketReachable = null,Object? sampleObjectCount = null,}) {
  return _then(_self.copyWith(
bucketReachable: null == bucketReachable ? _self.bucketReachable : bucketReachable // ignore: cast_nullable_to_non_nullable
as bool,sampleObjectCount: null == sampleObjectCount ? _self.sampleObjectCount : sampleObjectCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [HealthzResponseR2].
extension HealthzResponseR2Patterns on HealthzResponseR2 {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HealthzResponseR2 value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HealthzResponseR2() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HealthzResponseR2 value)  $default,){
final _that = this;
switch (_that) {
case _HealthzResponseR2():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HealthzResponseR2 value)?  $default,){
final _that = this;
switch (_that) {
case _HealthzResponseR2() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'bucket_reachable')  bool bucketReachable, @JsonKey(name: 'sample_object_count')  int sampleObjectCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HealthzResponseR2() when $default != null:
return $default(_that.bucketReachable,_that.sampleObjectCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'bucket_reachable')  bool bucketReachable, @JsonKey(name: 'sample_object_count')  int sampleObjectCount)  $default,) {final _that = this;
switch (_that) {
case _HealthzResponseR2():
return $default(_that.bucketReachable,_that.sampleObjectCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'bucket_reachable')  bool bucketReachable, @JsonKey(name: 'sample_object_count')  int sampleObjectCount)?  $default,) {final _that = this;
switch (_that) {
case _HealthzResponseR2() when $default != null:
return $default(_that.bucketReachable,_that.sampleObjectCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HealthzResponseR2 implements HealthzResponseR2 {
  const _HealthzResponseR2({@JsonKey(name: 'bucket_reachable') required this.bucketReachable, @JsonKey(name: 'sample_object_count') required this.sampleObjectCount});
  factory _HealthzResponseR2.fromJson(Map<String, dynamic> json) => _$HealthzResponseR2FromJson(json);

@override@JsonKey(name: 'bucket_reachable') final  bool bucketReachable;
@override@JsonKey(name: 'sample_object_count') final  int sampleObjectCount;

/// Create a copy of HealthzResponseR2
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HealthzResponseR2CopyWith<_HealthzResponseR2> get copyWith => __$HealthzResponseR2CopyWithImpl<_HealthzResponseR2>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HealthzResponseR2ToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HealthzResponseR2&&(identical(other.bucketReachable, bucketReachable) || other.bucketReachable == bucketReachable)&&(identical(other.sampleObjectCount, sampleObjectCount) || other.sampleObjectCount == sampleObjectCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bucketReachable,sampleObjectCount);

@override
String toString() {
  return 'HealthzResponseR2(bucketReachable: $bucketReachable, sampleObjectCount: $sampleObjectCount)';
}


}

/// @nodoc
abstract mixin class _$HealthzResponseR2CopyWith<$Res> implements $HealthzResponseR2CopyWith<$Res> {
  factory _$HealthzResponseR2CopyWith(_HealthzResponseR2 value, $Res Function(_HealthzResponseR2) _then) = __$HealthzResponseR2CopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'bucket_reachable') bool bucketReachable,@JsonKey(name: 'sample_object_count') int sampleObjectCount
});




}
/// @nodoc
class __$HealthzResponseR2CopyWithImpl<$Res>
    implements _$HealthzResponseR2CopyWith<$Res> {
  __$HealthzResponseR2CopyWithImpl(this._self, this._then);

  final _HealthzResponseR2 _self;
  final $Res Function(_HealthzResponseR2) _then;

/// Create a copy of HealthzResponseR2
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bucketReachable = null,Object? sampleObjectCount = null,}) {
  return _then(_HealthzResponseR2(
bucketReachable: null == bucketReachable ? _self.bucketReachable : bucketReachable // ignore: cast_nullable_to_non_nullable
as bool,sampleObjectCount: null == sampleObjectCount ? _self.sampleObjectCount : sampleObjectCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$LinksBackfillResponse {

@JsonKey(name: 'scanned') int get scanned;@JsonKey(name: 'updated') int get updated;@JsonKey(name: 'links') int get links;@JsonKey(name: 'next_cursor') String? get nextCursor;
/// Create a copy of LinksBackfillResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinksBackfillResponseCopyWith<LinksBackfillResponse> get copyWith => _$LinksBackfillResponseCopyWithImpl<LinksBackfillResponse>(this as LinksBackfillResponse, _$identity);

  /// Serializes this LinksBackfillResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinksBackfillResponse&&(identical(other.scanned, scanned) || other.scanned == scanned)&&(identical(other.updated, updated) || other.updated == updated)&&(identical(other.links, links) || other.links == links)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,scanned,updated,links,nextCursor);

@override
String toString() {
  return 'LinksBackfillResponse(scanned: $scanned, updated: $updated, links: $links, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $LinksBackfillResponseCopyWith<$Res>  {
  factory $LinksBackfillResponseCopyWith(LinksBackfillResponse value, $Res Function(LinksBackfillResponse) _then) = _$LinksBackfillResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'scanned') int scanned,@JsonKey(name: 'updated') int updated,@JsonKey(name: 'links') int links,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class _$LinksBackfillResponseCopyWithImpl<$Res>
    implements $LinksBackfillResponseCopyWith<$Res> {
  _$LinksBackfillResponseCopyWithImpl(this._self, this._then);

  final LinksBackfillResponse _self;
  final $Res Function(LinksBackfillResponse) _then;

/// Create a copy of LinksBackfillResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scanned = null,Object? updated = null,Object? links = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
scanned: null == scanned ? _self.scanned : scanned // ignore: cast_nullable_to_non_nullable
as int,updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,links: null == links ? _self.links : links // ignore: cast_nullable_to_non_nullable
as int,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LinksBackfillResponse].
extension LinksBackfillResponsePatterns on LinksBackfillResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LinksBackfillResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LinksBackfillResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LinksBackfillResponse value)  $default,){
final _that = this;
switch (_that) {
case _LinksBackfillResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LinksBackfillResponse value)?  $default,){
final _that = this;
switch (_that) {
case _LinksBackfillResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'scanned')  int scanned, @JsonKey(name: 'updated')  int updated, @JsonKey(name: 'links')  int links, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LinksBackfillResponse() when $default != null:
return $default(_that.scanned,_that.updated,_that.links,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'scanned')  int scanned, @JsonKey(name: 'updated')  int updated, @JsonKey(name: 'links')  int links, @JsonKey(name: 'next_cursor')  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _LinksBackfillResponse():
return $default(_that.scanned,_that.updated,_that.links,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'scanned')  int scanned, @JsonKey(name: 'updated')  int updated, @JsonKey(name: 'links')  int links, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _LinksBackfillResponse() when $default != null:
return $default(_that.scanned,_that.updated,_that.links,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LinksBackfillResponse implements LinksBackfillResponse {
  const _LinksBackfillResponse({@JsonKey(name: 'scanned') required this.scanned, @JsonKey(name: 'updated') required this.updated, @JsonKey(name: 'links') required this.links, @JsonKey(name: 'next_cursor') this.nextCursor});
  factory _LinksBackfillResponse.fromJson(Map<String, dynamic> json) => _$LinksBackfillResponseFromJson(json);

@override@JsonKey(name: 'scanned') final  int scanned;
@override@JsonKey(name: 'updated') final  int updated;
@override@JsonKey(name: 'links') final  int links;
@override@JsonKey(name: 'next_cursor') final  String? nextCursor;

/// Create a copy of LinksBackfillResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinksBackfillResponseCopyWith<_LinksBackfillResponse> get copyWith => __$LinksBackfillResponseCopyWithImpl<_LinksBackfillResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LinksBackfillResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinksBackfillResponse&&(identical(other.scanned, scanned) || other.scanned == scanned)&&(identical(other.updated, updated) || other.updated == updated)&&(identical(other.links, links) || other.links == links)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,scanned,updated,links,nextCursor);

@override
String toString() {
  return 'LinksBackfillResponse(scanned: $scanned, updated: $updated, links: $links, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$LinksBackfillResponseCopyWith<$Res> implements $LinksBackfillResponseCopyWith<$Res> {
  factory _$LinksBackfillResponseCopyWith(_LinksBackfillResponse value, $Res Function(_LinksBackfillResponse) _then) = __$LinksBackfillResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'scanned') int scanned,@JsonKey(name: 'updated') int updated,@JsonKey(name: 'links') int links,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class __$LinksBackfillResponseCopyWithImpl<$Res>
    implements _$LinksBackfillResponseCopyWith<$Res> {
  __$LinksBackfillResponseCopyWithImpl(this._self, this._then);

  final _LinksBackfillResponse _self;
  final $Res Function(_LinksBackfillResponse) _then;

/// Create a copy of LinksBackfillResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scanned = null,Object? updated = null,Object? links = null,Object? nextCursor = freezed,}) {
  return _then(_LinksBackfillResponse(
scanned: null == scanned ? _self.scanned : scanned // ignore: cast_nullable_to_non_nullable
as int,updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,links: null == links ? _self.links : links // ignore: cast_nullable_to_non_nullable
as int,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ListAgentKeysResponse {

@JsonKey(name: 'agent_id') String get agentId;@JsonKey(name: 'name') String get name;@JsonKey(name: 'keys') List<AgentKey> get keys;@JsonKey(name: 'next_cursor') String? get nextCursor;
/// Create a copy of ListAgentKeysResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListAgentKeysResponseCopyWith<ListAgentKeysResponse> get copyWith => _$ListAgentKeysResponseCopyWithImpl<ListAgentKeysResponse>(this as ListAgentKeysResponse, _$identity);

  /// Serializes this ListAgentKeysResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListAgentKeysResponse&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.keys, keys)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,agentId,name,const DeepCollectionEquality().hash(keys),nextCursor);

@override
String toString() {
  return 'ListAgentKeysResponse(agentId: $agentId, name: $name, keys: $keys, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $ListAgentKeysResponseCopyWith<$Res>  {
  factory $ListAgentKeysResponseCopyWith(ListAgentKeysResponse value, $Res Function(ListAgentKeysResponse) _then) = _$ListAgentKeysResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'agent_id') String agentId,@JsonKey(name: 'name') String name,@JsonKey(name: 'keys') List<AgentKey> keys,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class _$ListAgentKeysResponseCopyWithImpl<$Res>
    implements $ListAgentKeysResponseCopyWith<$Res> {
  _$ListAgentKeysResponseCopyWithImpl(this._self, this._then);

  final ListAgentKeysResponse _self;
  final $Res Function(ListAgentKeysResponse) _then;

/// Create a copy of ListAgentKeysResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? agentId = null,Object? name = null,Object? keys = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,keys: null == keys ? _self.keys : keys // ignore: cast_nullable_to_non_nullable
as List<AgentKey>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ListAgentKeysResponse].
extension ListAgentKeysResponsePatterns on ListAgentKeysResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListAgentKeysResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListAgentKeysResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListAgentKeysResponse value)  $default,){
final _that = this;
switch (_that) {
case _ListAgentKeysResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListAgentKeysResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ListAgentKeysResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'name')  String name, @JsonKey(name: 'keys')  List<AgentKey> keys, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListAgentKeysResponse() when $default != null:
return $default(_that.agentId,_that.name,_that.keys,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'name')  String name, @JsonKey(name: 'keys')  List<AgentKey> keys, @JsonKey(name: 'next_cursor')  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _ListAgentKeysResponse():
return $default(_that.agentId,_that.name,_that.keys,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'name')  String name, @JsonKey(name: 'keys')  List<AgentKey> keys, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _ListAgentKeysResponse() when $default != null:
return $default(_that.agentId,_that.name,_that.keys,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListAgentKeysResponse implements ListAgentKeysResponse {
  const _ListAgentKeysResponse({@JsonKey(name: 'agent_id') required this.agentId, @JsonKey(name: 'name') required this.name, @JsonKey(name: 'keys') required final  List<AgentKey> keys, @JsonKey(name: 'next_cursor') this.nextCursor}): _keys = keys;
  factory _ListAgentKeysResponse.fromJson(Map<String, dynamic> json) => _$ListAgentKeysResponseFromJson(json);

@override@JsonKey(name: 'agent_id') final  String agentId;
@override@JsonKey(name: 'name') final  String name;
 final  List<AgentKey> _keys;
@override@JsonKey(name: 'keys') List<AgentKey> get keys {
  if (_keys is EqualUnmodifiableListView) return _keys;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keys);
}

@override@JsonKey(name: 'next_cursor') final  String? nextCursor;

/// Create a copy of ListAgentKeysResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListAgentKeysResponseCopyWith<_ListAgentKeysResponse> get copyWith => __$ListAgentKeysResponseCopyWithImpl<_ListAgentKeysResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListAgentKeysResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListAgentKeysResponse&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other._keys, _keys)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,agentId,name,const DeepCollectionEquality().hash(_keys),nextCursor);

@override
String toString() {
  return 'ListAgentKeysResponse(agentId: $agentId, name: $name, keys: $keys, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$ListAgentKeysResponseCopyWith<$Res> implements $ListAgentKeysResponseCopyWith<$Res> {
  factory _$ListAgentKeysResponseCopyWith(_ListAgentKeysResponse value, $Res Function(_ListAgentKeysResponse) _then) = __$ListAgentKeysResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'agent_id') String agentId,@JsonKey(name: 'name') String name,@JsonKey(name: 'keys') List<AgentKey> keys,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class __$ListAgentKeysResponseCopyWithImpl<$Res>
    implements _$ListAgentKeysResponseCopyWith<$Res> {
  __$ListAgentKeysResponseCopyWithImpl(this._self, this._then);

  final _ListAgentKeysResponse _self;
  final $Res Function(_ListAgentKeysResponse) _then;

/// Create a copy of ListAgentKeysResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? agentId = null,Object? name = null,Object? keys = null,Object? nextCursor = freezed,}) {
  return _then(_ListAgentKeysResponse(
agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,keys: null == keys ? _self._keys : keys // ignore: cast_nullable_to_non_nullable
as List<AgentKey>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AgentKey {

@JsonKey(name: 'id') String get id;@JsonKey(name: 'key_prefix') String get keyPrefix;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'expired') bool get expired;@JsonKey(name: 'revoked_at') DateTime? get revokedAt;@JsonKey(name: 'expires_at') DateTime? get expiresAt;
/// Create a copy of AgentKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentKeyCopyWith<AgentKey> get copyWith => _$AgentKeyCopyWithImpl<AgentKey>(this as AgentKey, _$identity);

  /// Serializes this AgentKey to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentKey&&(identical(other.id, id) || other.id == id)&&(identical(other.keyPrefix, keyPrefix) || other.keyPrefix == keyPrefix)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.expired, expired) || other.expired == expired)&&(identical(other.revokedAt, revokedAt) || other.revokedAt == revokedAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,keyPrefix,createdAt,expired,revokedAt,expiresAt);

@override
String toString() {
  return 'AgentKey(id: $id, keyPrefix: $keyPrefix, createdAt: $createdAt, expired: $expired, revokedAt: $revokedAt, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class $AgentKeyCopyWith<$Res>  {
  factory $AgentKeyCopyWith(AgentKey value, $Res Function(AgentKey) _then) = _$AgentKeyCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'key_prefix') String keyPrefix,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'expired') bool expired,@JsonKey(name: 'revoked_at') DateTime? revokedAt,@JsonKey(name: 'expires_at') DateTime? expiresAt
});




}
/// @nodoc
class _$AgentKeyCopyWithImpl<$Res>
    implements $AgentKeyCopyWith<$Res> {
  _$AgentKeyCopyWithImpl(this._self, this._then);

  final AgentKey _self;
  final $Res Function(AgentKey) _then;

/// Create a copy of AgentKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? keyPrefix = null,Object? createdAt = null,Object? expired = null,Object? revokedAt = freezed,Object? expiresAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,keyPrefix: null == keyPrefix ? _self.keyPrefix : keyPrefix // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,expired: null == expired ? _self.expired : expired // ignore: cast_nullable_to_non_nullable
as bool,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentKey].
extension AgentKeyPatterns on AgentKey {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentKey value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentKey() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentKey value)  $default,){
final _that = this;
switch (_that) {
case _AgentKey():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentKey value)?  $default,){
final _that = this;
switch (_that) {
case _AgentKey() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'key_prefix')  String keyPrefix, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'expired')  bool expired, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentKey() when $default != null:
return $default(_that.id,_that.keyPrefix,_that.createdAt,_that.expired,_that.revokedAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'key_prefix')  String keyPrefix, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'expired')  bool expired, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt)  $default,) {final _that = this;
switch (_that) {
case _AgentKey():
return $default(_that.id,_that.keyPrefix,_that.createdAt,_that.expired,_that.revokedAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'key_prefix')  String keyPrefix, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'expired')  bool expired, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _AgentKey() when $default != null:
return $default(_that.id,_that.keyPrefix,_that.createdAt,_that.expired,_that.revokedAt,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentKey extends AgentKey {
  const _AgentKey({@JsonKey(name: 'id') required this.id, @JsonKey(name: 'key_prefix') required this.keyPrefix, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'expired') required this.expired, @JsonKey(name: 'revoked_at') this.revokedAt, @JsonKey(name: 'expires_at') this.expiresAt}): super._();
  factory _AgentKey.fromJson(Map<String, dynamic> json) => _$AgentKeyFromJson(json);

@override@JsonKey(name: 'id') final  String id;
@override@JsonKey(name: 'key_prefix') final  String keyPrefix;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'expired') final  bool expired;
@override@JsonKey(name: 'revoked_at') final  DateTime? revokedAt;
@override@JsonKey(name: 'expires_at') final  DateTime? expiresAt;

/// Create a copy of AgentKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentKeyCopyWith<_AgentKey> get copyWith => __$AgentKeyCopyWithImpl<_AgentKey>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentKeyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentKey&&(identical(other.id, id) || other.id == id)&&(identical(other.keyPrefix, keyPrefix) || other.keyPrefix == keyPrefix)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.expired, expired) || other.expired == expired)&&(identical(other.revokedAt, revokedAt) || other.revokedAt == revokedAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,keyPrefix,createdAt,expired,revokedAt,expiresAt);

@override
String toString() {
  return 'AgentKey(id: $id, keyPrefix: $keyPrefix, createdAt: $createdAt, expired: $expired, revokedAt: $revokedAt, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$AgentKeyCopyWith<$Res> implements $AgentKeyCopyWith<$Res> {
  factory _$AgentKeyCopyWith(_AgentKey value, $Res Function(_AgentKey) _then) = __$AgentKeyCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'key_prefix') String keyPrefix,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'expired') bool expired,@JsonKey(name: 'revoked_at') DateTime? revokedAt,@JsonKey(name: 'expires_at') DateTime? expiresAt
});




}
/// @nodoc
class __$AgentKeyCopyWithImpl<$Res>
    implements _$AgentKeyCopyWith<$Res> {
  __$AgentKeyCopyWithImpl(this._self, this._then);

  final _AgentKey _self;
  final $Res Function(_AgentKey) _then;

/// Create a copy of AgentKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? keyPrefix = null,Object? createdAt = null,Object? expired = null,Object? revokedAt = freezed,Object? expiresAt = freezed,}) {
  return _then(_AgentKey(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,keyPrefix: null == keyPrefix ? _self.keyPrefix : keyPrefix // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,expired: null == expired ? _self.expired : expired // ignore: cast_nullable_to_non_nullable
as bool,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$ListAgentsResponse {

@JsonKey(name: 'agents') List<AgentListing> get agents;@JsonKey(name: 'next_cursor') String? get nextCursor;
/// Create a copy of ListAgentsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListAgentsResponseCopyWith<ListAgentsResponse> get copyWith => _$ListAgentsResponseCopyWithImpl<ListAgentsResponse>(this as ListAgentsResponse, _$identity);

  /// Serializes this ListAgentsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListAgentsResponse&&const DeepCollectionEquality().equals(other.agents, agents)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(agents),nextCursor);

@override
String toString() {
  return 'ListAgentsResponse(agents: $agents, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $ListAgentsResponseCopyWith<$Res>  {
  factory $ListAgentsResponseCopyWith(ListAgentsResponse value, $Res Function(ListAgentsResponse) _then) = _$ListAgentsResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'agents') List<AgentListing> agents,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class _$ListAgentsResponseCopyWithImpl<$Res>
    implements $ListAgentsResponseCopyWith<$Res> {
  _$ListAgentsResponseCopyWithImpl(this._self, this._then);

  final ListAgentsResponse _self;
  final $Res Function(ListAgentsResponse) _then;

/// Create a copy of ListAgentsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? agents = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
agents: null == agents ? _self.agents : agents // ignore: cast_nullable_to_non_nullable
as List<AgentListing>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ListAgentsResponse].
extension ListAgentsResponsePatterns on ListAgentsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListAgentsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListAgentsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListAgentsResponse value)  $default,){
final _that = this;
switch (_that) {
case _ListAgentsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListAgentsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ListAgentsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'agents')  List<AgentListing> agents, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListAgentsResponse() when $default != null:
return $default(_that.agents,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'agents')  List<AgentListing> agents, @JsonKey(name: 'next_cursor')  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _ListAgentsResponse():
return $default(_that.agents,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'agents')  List<AgentListing> agents, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _ListAgentsResponse() when $default != null:
return $default(_that.agents,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListAgentsResponse implements ListAgentsResponse {
  const _ListAgentsResponse({@JsonKey(name: 'agents') required final  List<AgentListing> agents, @JsonKey(name: 'next_cursor') this.nextCursor}): _agents = agents;
  factory _ListAgentsResponse.fromJson(Map<String, dynamic> json) => _$ListAgentsResponseFromJson(json);

 final  List<AgentListing> _agents;
@override@JsonKey(name: 'agents') List<AgentListing> get agents {
  if (_agents is EqualUnmodifiableListView) return _agents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_agents);
}

@override@JsonKey(name: 'next_cursor') final  String? nextCursor;

/// Create a copy of ListAgentsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListAgentsResponseCopyWith<_ListAgentsResponse> get copyWith => __$ListAgentsResponseCopyWithImpl<_ListAgentsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListAgentsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListAgentsResponse&&const DeepCollectionEquality().equals(other._agents, _agents)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_agents),nextCursor);

@override
String toString() {
  return 'ListAgentsResponse(agents: $agents, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$ListAgentsResponseCopyWith<$Res> implements $ListAgentsResponseCopyWith<$Res> {
  factory _$ListAgentsResponseCopyWith(_ListAgentsResponse value, $Res Function(_ListAgentsResponse) _then) = __$ListAgentsResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'agents') List<AgentListing> agents,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class __$ListAgentsResponseCopyWithImpl<$Res>
    implements _$ListAgentsResponseCopyWith<$Res> {
  __$ListAgentsResponseCopyWithImpl(this._self, this._then);

  final _ListAgentsResponse _self;
  final $Res Function(_ListAgentsResponse) _then;

/// Create a copy of ListAgentsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? agents = null,Object? nextCursor = freezed,}) {
  return _then(_ListAgentsResponse(
agents: null == agents ? _self._agents : agents // ignore: cast_nullable_to_non_nullable
as List<AgentListing>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AgentListing {

@JsonKey(name: 'id') String get id;@JsonKey(name: 'name') String get name;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'active_keys') int get activeKeys;@JsonKey(name: 'total_keys') int get totalKeys;@JsonKey(name: 'live_docs') int get liveDocs;
/// Create a copy of AgentListing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentListingCopyWith<AgentListing> get copyWith => _$AgentListingCopyWithImpl<AgentListing>(this as AgentListing, _$identity);

  /// Serializes this AgentListing to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentListing&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.activeKeys, activeKeys) || other.activeKeys == activeKeys)&&(identical(other.totalKeys, totalKeys) || other.totalKeys == totalKeys)&&(identical(other.liveDocs, liveDocs) || other.liveDocs == liveDocs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,createdAt,activeKeys,totalKeys,liveDocs);

@override
String toString() {
  return 'AgentListing(id: $id, name: $name, createdAt: $createdAt, activeKeys: $activeKeys, totalKeys: $totalKeys, liveDocs: $liveDocs)';
}


}

/// @nodoc
abstract mixin class $AgentListingCopyWith<$Res>  {
  factory $AgentListingCopyWith(AgentListing value, $Res Function(AgentListing) _then) = _$AgentListingCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'name') String name,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'active_keys') int activeKeys,@JsonKey(name: 'total_keys') int totalKeys,@JsonKey(name: 'live_docs') int liveDocs
});




}
/// @nodoc
class _$AgentListingCopyWithImpl<$Res>
    implements $AgentListingCopyWith<$Res> {
  _$AgentListingCopyWithImpl(this._self, this._then);

  final AgentListing _self;
  final $Res Function(AgentListing) _then;

/// Create a copy of AgentListing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? createdAt = null,Object? activeKeys = null,Object? totalKeys = null,Object? liveDocs = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,activeKeys: null == activeKeys ? _self.activeKeys : activeKeys // ignore: cast_nullable_to_non_nullable
as int,totalKeys: null == totalKeys ? _self.totalKeys : totalKeys // ignore: cast_nullable_to_non_nullable
as int,liveDocs: null == liveDocs ? _self.liveDocs : liveDocs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentListing].
extension AgentListingPatterns on AgentListing {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentListing value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentListing() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentListing value)  $default,){
final _that = this;
switch (_that) {
case _AgentListing():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentListing value)?  $default,){
final _that = this;
switch (_that) {
case _AgentListing() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'name')  String name, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'active_keys')  int activeKeys, @JsonKey(name: 'total_keys')  int totalKeys, @JsonKey(name: 'live_docs')  int liveDocs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentListing() when $default != null:
return $default(_that.id,_that.name,_that.createdAt,_that.activeKeys,_that.totalKeys,_that.liveDocs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'name')  String name, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'active_keys')  int activeKeys, @JsonKey(name: 'total_keys')  int totalKeys, @JsonKey(name: 'live_docs')  int liveDocs)  $default,) {final _that = this;
switch (_that) {
case _AgentListing():
return $default(_that.id,_that.name,_that.createdAt,_that.activeKeys,_that.totalKeys,_that.liveDocs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'name')  String name, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'active_keys')  int activeKeys, @JsonKey(name: 'total_keys')  int totalKeys, @JsonKey(name: 'live_docs')  int liveDocs)?  $default,) {final _that = this;
switch (_that) {
case _AgentListing() when $default != null:
return $default(_that.id,_that.name,_that.createdAt,_that.activeKeys,_that.totalKeys,_that.liveDocs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentListing implements AgentListing {
  const _AgentListing({@JsonKey(name: 'id') required this.id, @JsonKey(name: 'name') required this.name, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'active_keys') required this.activeKeys, @JsonKey(name: 'total_keys') required this.totalKeys, @JsonKey(name: 'live_docs') required this.liveDocs});
  factory _AgentListing.fromJson(Map<String, dynamic> json) => _$AgentListingFromJson(json);

@override@JsonKey(name: 'id') final  String id;
@override@JsonKey(name: 'name') final  String name;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'active_keys') final  int activeKeys;
@override@JsonKey(name: 'total_keys') final  int totalKeys;
@override@JsonKey(name: 'live_docs') final  int liveDocs;

/// Create a copy of AgentListing
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentListingCopyWith<_AgentListing> get copyWith => __$AgentListingCopyWithImpl<_AgentListing>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentListingToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentListing&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.activeKeys, activeKeys) || other.activeKeys == activeKeys)&&(identical(other.totalKeys, totalKeys) || other.totalKeys == totalKeys)&&(identical(other.liveDocs, liveDocs) || other.liveDocs == liveDocs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,createdAt,activeKeys,totalKeys,liveDocs);

@override
String toString() {
  return 'AgentListing(id: $id, name: $name, createdAt: $createdAt, activeKeys: $activeKeys, totalKeys: $totalKeys, liveDocs: $liveDocs)';
}


}

/// @nodoc
abstract mixin class _$AgentListingCopyWith<$Res> implements $AgentListingCopyWith<$Res> {
  factory _$AgentListingCopyWith(_AgentListing value, $Res Function(_AgentListing) _then) = __$AgentListingCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'name') String name,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'active_keys') int activeKeys,@JsonKey(name: 'total_keys') int totalKeys,@JsonKey(name: 'live_docs') int liveDocs
});




}
/// @nodoc
class __$AgentListingCopyWithImpl<$Res>
    implements _$AgentListingCopyWith<$Res> {
  __$AgentListingCopyWithImpl(this._self, this._then);

  final _AgentListing _self;
  final $Res Function(_AgentListing) _then;

/// Create a copy of AgentListing
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? createdAt = null,Object? activeKeys = null,Object? totalKeys = null,Object? liveDocs = null,}) {
  return _then(_AgentListing(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,activeKeys: null == activeKeys ? _self.activeKeys : activeKeys // ignore: cast_nullable_to_non_nullable
as int,totalKeys: null == totalKeys ? _self.totalKeys : totalKeys // ignore: cast_nullable_to_non_nullable
as int,liveDocs: null == liveDocs ? _self.liveDocs : liveDocs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ListAuditResponse {

@JsonKey(name: 'events') List<AuditEvent> get events;@JsonKey(name: 'next_cursor') String? get nextCursor;
/// Create a copy of ListAuditResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListAuditResponseCopyWith<ListAuditResponse> get copyWith => _$ListAuditResponseCopyWithImpl<ListAuditResponse>(this as ListAuditResponse, _$identity);

  /// Serializes this ListAuditResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListAuditResponse&&const DeepCollectionEquality().equals(other.events, events)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(events),nextCursor);

@override
String toString() {
  return 'ListAuditResponse(events: $events, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $ListAuditResponseCopyWith<$Res>  {
  factory $ListAuditResponseCopyWith(ListAuditResponse value, $Res Function(ListAuditResponse) _then) = _$ListAuditResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'events') List<AuditEvent> events,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class _$ListAuditResponseCopyWithImpl<$Res>
    implements $ListAuditResponseCopyWith<$Res> {
  _$ListAuditResponseCopyWithImpl(this._self, this._then);

  final ListAuditResponse _self;
  final $Res Function(ListAuditResponse) _then;

/// Create a copy of ListAuditResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? events = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<AuditEvent>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ListAuditResponse].
extension ListAuditResponsePatterns on ListAuditResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListAuditResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListAuditResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListAuditResponse value)  $default,){
final _that = this;
switch (_that) {
case _ListAuditResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListAuditResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ListAuditResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'events')  List<AuditEvent> events, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListAuditResponse() when $default != null:
return $default(_that.events,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'events')  List<AuditEvent> events, @JsonKey(name: 'next_cursor')  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _ListAuditResponse():
return $default(_that.events,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'events')  List<AuditEvent> events, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _ListAuditResponse() when $default != null:
return $default(_that.events,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListAuditResponse implements ListAuditResponse {
  const _ListAuditResponse({@JsonKey(name: 'events') required final  List<AuditEvent> events, @JsonKey(name: 'next_cursor') this.nextCursor}): _events = events;
  factory _ListAuditResponse.fromJson(Map<String, dynamic> json) => _$ListAuditResponseFromJson(json);

 final  List<AuditEvent> _events;
@override@JsonKey(name: 'events') List<AuditEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

@override@JsonKey(name: 'next_cursor') final  String? nextCursor;

/// Create a copy of ListAuditResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListAuditResponseCopyWith<_ListAuditResponse> get copyWith => __$ListAuditResponseCopyWithImpl<_ListAuditResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListAuditResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListAuditResponse&&const DeepCollectionEquality().equals(other._events, _events)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_events),nextCursor);

@override
String toString() {
  return 'ListAuditResponse(events: $events, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$ListAuditResponseCopyWith<$Res> implements $ListAuditResponseCopyWith<$Res> {
  factory _$ListAuditResponseCopyWith(_ListAuditResponse value, $Res Function(_ListAuditResponse) _then) = __$ListAuditResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'events') List<AuditEvent> events,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class __$ListAuditResponseCopyWithImpl<$Res>
    implements _$ListAuditResponseCopyWith<$Res> {
  __$ListAuditResponseCopyWithImpl(this._self, this._then);

  final _ListAuditResponse _self;
  final $Res Function(_ListAuditResponse) _then;

/// Create a copy of ListAuditResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? events = null,Object? nextCursor = freezed,}) {
  return _then(_ListAuditResponse(
events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<AuditEvent>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ListDocumentsResponse {

@JsonKey(name: 'documents') List<DocumentListing> get documents;@JsonKey(name: 'next_cursor') String? get nextCursor;
/// Create a copy of ListDocumentsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListDocumentsResponseCopyWith<ListDocumentsResponse> get copyWith => _$ListDocumentsResponseCopyWithImpl<ListDocumentsResponse>(this as ListDocumentsResponse, _$identity);

  /// Serializes this ListDocumentsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListDocumentsResponse&&const DeepCollectionEquality().equals(other.documents, documents)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(documents),nextCursor);

@override
String toString() {
  return 'ListDocumentsResponse(documents: $documents, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $ListDocumentsResponseCopyWith<$Res>  {
  factory $ListDocumentsResponseCopyWith(ListDocumentsResponse value, $Res Function(ListDocumentsResponse) _then) = _$ListDocumentsResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'documents') List<DocumentListing> documents,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class _$ListDocumentsResponseCopyWithImpl<$Res>
    implements $ListDocumentsResponseCopyWith<$Res> {
  _$ListDocumentsResponseCopyWithImpl(this._self, this._then);

  final ListDocumentsResponse _self;
  final $Res Function(ListDocumentsResponse) _then;

/// Create a copy of ListDocumentsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? documents = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as List<DocumentListing>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ListDocumentsResponse].
extension ListDocumentsResponsePatterns on ListDocumentsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListDocumentsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListDocumentsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListDocumentsResponse value)  $default,){
final _that = this;
switch (_that) {
case _ListDocumentsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListDocumentsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ListDocumentsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'documents')  List<DocumentListing> documents, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListDocumentsResponse() when $default != null:
return $default(_that.documents,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'documents')  List<DocumentListing> documents, @JsonKey(name: 'next_cursor')  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _ListDocumentsResponse():
return $default(_that.documents,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'documents')  List<DocumentListing> documents, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _ListDocumentsResponse() when $default != null:
return $default(_that.documents,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListDocumentsResponse implements ListDocumentsResponse {
  const _ListDocumentsResponse({@JsonKey(name: 'documents') required final  List<DocumentListing> documents, @JsonKey(name: 'next_cursor') this.nextCursor}): _documents = documents;
  factory _ListDocumentsResponse.fromJson(Map<String, dynamic> json) => _$ListDocumentsResponseFromJson(json);

 final  List<DocumentListing> _documents;
@override@JsonKey(name: 'documents') List<DocumentListing> get documents {
  if (_documents is EqualUnmodifiableListView) return _documents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documents);
}

@override@JsonKey(name: 'next_cursor') final  String? nextCursor;

/// Create a copy of ListDocumentsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListDocumentsResponseCopyWith<_ListDocumentsResponse> get copyWith => __$ListDocumentsResponseCopyWithImpl<_ListDocumentsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListDocumentsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListDocumentsResponse&&const DeepCollectionEquality().equals(other._documents, _documents)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_documents),nextCursor);

@override
String toString() {
  return 'ListDocumentsResponse(documents: $documents, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$ListDocumentsResponseCopyWith<$Res> implements $ListDocumentsResponseCopyWith<$Res> {
  factory _$ListDocumentsResponseCopyWith(_ListDocumentsResponse value, $Res Function(_ListDocumentsResponse) _then) = __$ListDocumentsResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'documents') List<DocumentListing> documents,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class __$ListDocumentsResponseCopyWithImpl<$Res>
    implements _$ListDocumentsResponseCopyWith<$Res> {
  __$ListDocumentsResponseCopyWithImpl(this._self, this._then);

  final _ListDocumentsResponse _self;
  final $Res Function(_ListDocumentsResponse) _then;

/// Create a copy of ListDocumentsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? documents = null,Object? nextCursor = freezed,}) {
  return _then(_ListDocumentsResponse(
documents: null == documents ? _self._documents : documents // ignore: cast_nullable_to_non_nullable
as List<DocumentListing>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ListNotesResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'state') String get state;@JsonKey(name: 'open_notes_for_agent') int get openNotesForAgent;@JsonKey(name: 'open_notes_for_operator') int get openNotesForOperator;@JsonKey(name: 'notes_untrusted') bool get notesUntrusted;@JsonKey(name: 'notes') List<DocumentNote> get notes;@JsonKey(name: 'next_cursor') String? get nextCursor;
/// Create a copy of ListNotesResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListNotesResponseCopyWith<ListNotesResponse> get copyWith => _$ListNotesResponseCopyWithImpl<ListNotesResponse>(this as ListNotesResponse, _$identity);

  /// Serializes this ListNotesResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListNotesResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.state, state) || other.state == state)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&(identical(other.notesUntrusted, notesUntrusted) || other.notesUntrusted == notesUntrusted)&&const DeepCollectionEquality().equals(other.notes, notes)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,state,openNotesForAgent,openNotesForOperator,notesUntrusted,const DeepCollectionEquality().hash(notes),nextCursor);

@override
String toString() {
  return 'ListNotesResponse(publicId: $publicId, state: $state, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, notesUntrusted: $notesUntrusted, notes: $notes, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $ListNotesResponseCopyWith<$Res>  {
  factory $ListNotesResponseCopyWith(ListNotesResponse value, $Res Function(ListNotesResponse) _then) = _$ListNotesResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'state') String state,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'notes_untrusted') bool notesUntrusted,@JsonKey(name: 'notes') List<DocumentNote> notes,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class _$ListNotesResponseCopyWithImpl<$Res>
    implements $ListNotesResponseCopyWith<$Res> {
  _$ListNotesResponseCopyWithImpl(this._self, this._then);

  final ListNotesResponse _self;
  final $Res Function(ListNotesResponse) _then;

/// Create a copy of ListNotesResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? state = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? notesUntrusted = null,Object? notes = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,notesUntrusted: null == notesUntrusted ? _self.notesUntrusted : notesUntrusted // ignore: cast_nullable_to_non_nullable
as bool,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as List<DocumentNote>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ListNotesResponse].
extension ListNotesResponsePatterns on ListNotesResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListNotesResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListNotesResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListNotesResponse value)  $default,){
final _that = this;
switch (_that) {
case _ListNotesResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListNotesResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ListNotesResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'state')  String state, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'notes_untrusted')  bool notesUntrusted, @JsonKey(name: 'notes')  List<DocumentNote> notes, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListNotesResponse() when $default != null:
return $default(_that.publicId,_that.state,_that.openNotesForAgent,_that.openNotesForOperator,_that.notesUntrusted,_that.notes,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'state')  String state, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'notes_untrusted')  bool notesUntrusted, @JsonKey(name: 'notes')  List<DocumentNote> notes, @JsonKey(name: 'next_cursor')  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _ListNotesResponse():
return $default(_that.publicId,_that.state,_that.openNotesForAgent,_that.openNotesForOperator,_that.notesUntrusted,_that.notes,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'state')  String state, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'notes_untrusted')  bool notesUntrusted, @JsonKey(name: 'notes')  List<DocumentNote> notes, @JsonKey(name: 'next_cursor')  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _ListNotesResponse() when $default != null:
return $default(_that.publicId,_that.state,_that.openNotesForAgent,_that.openNotesForOperator,_that.notesUntrusted,_that.notes,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListNotesResponse implements ListNotesResponse {
  const _ListNotesResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'state') required this.state, @JsonKey(name: 'open_notes_for_agent') required this.openNotesForAgent, @JsonKey(name: 'open_notes_for_operator') required this.openNotesForOperator, @JsonKey(name: 'notes_untrusted') required this.notesUntrusted, @JsonKey(name: 'notes') required final  List<DocumentNote> notes, @JsonKey(name: 'next_cursor') this.nextCursor}): _notes = notes;
  factory _ListNotesResponse.fromJson(Map<String, dynamic> json) => _$ListNotesResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'state') final  String state;
@override@JsonKey(name: 'open_notes_for_agent') final  int openNotesForAgent;
@override@JsonKey(name: 'open_notes_for_operator') final  int openNotesForOperator;
@override@JsonKey(name: 'notes_untrusted') final  bool notesUntrusted;
 final  List<DocumentNote> _notes;
@override@JsonKey(name: 'notes') List<DocumentNote> get notes {
  if (_notes is EqualUnmodifiableListView) return _notes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notes);
}

@override@JsonKey(name: 'next_cursor') final  String? nextCursor;

/// Create a copy of ListNotesResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListNotesResponseCopyWith<_ListNotesResponse> get copyWith => __$ListNotesResponseCopyWithImpl<_ListNotesResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListNotesResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListNotesResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.state, state) || other.state == state)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&(identical(other.notesUntrusted, notesUntrusted) || other.notesUntrusted == notesUntrusted)&&const DeepCollectionEquality().equals(other._notes, _notes)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,state,openNotesForAgent,openNotesForOperator,notesUntrusted,const DeepCollectionEquality().hash(_notes),nextCursor);

@override
String toString() {
  return 'ListNotesResponse(publicId: $publicId, state: $state, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, notesUntrusted: $notesUntrusted, notes: $notes, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$ListNotesResponseCopyWith<$Res> implements $ListNotesResponseCopyWith<$Res> {
  factory _$ListNotesResponseCopyWith(_ListNotesResponse value, $Res Function(_ListNotesResponse) _then) = __$ListNotesResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'state') String state,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'notes_untrusted') bool notesUntrusted,@JsonKey(name: 'notes') List<DocumentNote> notes,@JsonKey(name: 'next_cursor') String? nextCursor
});




}
/// @nodoc
class __$ListNotesResponseCopyWithImpl<$Res>
    implements _$ListNotesResponseCopyWith<$Res> {
  __$ListNotesResponseCopyWithImpl(this._self, this._then);

  final _ListNotesResponse _self;
  final $Res Function(_ListNotesResponse) _then;

/// Create a copy of ListNotesResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? state = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? notesUntrusted = null,Object? notes = null,Object? nextCursor = freezed,}) {
  return _then(_ListNotesResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,notesUntrusted: null == notesUntrusted ? _self.notesUntrusted : notesUntrusted // ignore: cast_nullable_to_non_nullable
as bool,notes: null == notes ? _self._notes : notes // ignore: cast_nullable_to_non_nullable
as List<DocumentNote>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ListOAuthClientsResponse {

@JsonKey(name: 'clients') List<OAuthClientSummary> get clients;@JsonKey(name: 'counts') ListOAuthClientsResponseCounts get counts;
/// Create a copy of ListOAuthClientsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListOAuthClientsResponseCopyWith<ListOAuthClientsResponse> get copyWith => _$ListOAuthClientsResponseCopyWithImpl<ListOAuthClientsResponse>(this as ListOAuthClientsResponse, _$identity);

  /// Serializes this ListOAuthClientsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListOAuthClientsResponse&&const DeepCollectionEquality().equals(other.clients, clients)&&(identical(other.counts, counts) || other.counts == counts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(clients),counts);

@override
String toString() {
  return 'ListOAuthClientsResponse(clients: $clients, counts: $counts)';
}


}

/// @nodoc
abstract mixin class $ListOAuthClientsResponseCopyWith<$Res>  {
  factory $ListOAuthClientsResponseCopyWith(ListOAuthClientsResponse value, $Res Function(ListOAuthClientsResponse) _then) = _$ListOAuthClientsResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'clients') List<OAuthClientSummary> clients,@JsonKey(name: 'counts') ListOAuthClientsResponseCounts counts
});


$ListOAuthClientsResponseCountsCopyWith<$Res> get counts;

}
/// @nodoc
class _$ListOAuthClientsResponseCopyWithImpl<$Res>
    implements $ListOAuthClientsResponseCopyWith<$Res> {
  _$ListOAuthClientsResponseCopyWithImpl(this._self, this._then);

  final ListOAuthClientsResponse _self;
  final $Res Function(ListOAuthClientsResponse) _then;

/// Create a copy of ListOAuthClientsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clients = null,Object? counts = null,}) {
  return _then(_self.copyWith(
clients: null == clients ? _self.clients : clients // ignore: cast_nullable_to_non_nullable
as List<OAuthClientSummary>,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as ListOAuthClientsResponseCounts,
  ));
}
/// Create a copy of ListOAuthClientsResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListOAuthClientsResponseCountsCopyWith<$Res> get counts {
  
  return $ListOAuthClientsResponseCountsCopyWith<$Res>(_self.counts, (value) {
    return _then(_self.copyWith(counts: value));
  });
}
}


/// Adds pattern-matching-related methods to [ListOAuthClientsResponse].
extension ListOAuthClientsResponsePatterns on ListOAuthClientsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListOAuthClientsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListOAuthClientsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListOAuthClientsResponse value)  $default,){
final _that = this;
switch (_that) {
case _ListOAuthClientsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListOAuthClientsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ListOAuthClientsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'clients')  List<OAuthClientSummary> clients, @JsonKey(name: 'counts')  ListOAuthClientsResponseCounts counts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListOAuthClientsResponse() when $default != null:
return $default(_that.clients,_that.counts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'clients')  List<OAuthClientSummary> clients, @JsonKey(name: 'counts')  ListOAuthClientsResponseCounts counts)  $default,) {final _that = this;
switch (_that) {
case _ListOAuthClientsResponse():
return $default(_that.clients,_that.counts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'clients')  List<OAuthClientSummary> clients, @JsonKey(name: 'counts')  ListOAuthClientsResponseCounts counts)?  $default,) {final _that = this;
switch (_that) {
case _ListOAuthClientsResponse() when $default != null:
return $default(_that.clients,_that.counts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListOAuthClientsResponse implements ListOAuthClientsResponse {
  const _ListOAuthClientsResponse({@JsonKey(name: 'clients') required final  List<OAuthClientSummary> clients, @JsonKey(name: 'counts') required this.counts}): _clients = clients;
  factory _ListOAuthClientsResponse.fromJson(Map<String, dynamic> json) => _$ListOAuthClientsResponseFromJson(json);

 final  List<OAuthClientSummary> _clients;
@override@JsonKey(name: 'clients') List<OAuthClientSummary> get clients {
  if (_clients is EqualUnmodifiableListView) return _clients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_clients);
}

@override@JsonKey(name: 'counts') final  ListOAuthClientsResponseCounts counts;

/// Create a copy of ListOAuthClientsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListOAuthClientsResponseCopyWith<_ListOAuthClientsResponse> get copyWith => __$ListOAuthClientsResponseCopyWithImpl<_ListOAuthClientsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListOAuthClientsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListOAuthClientsResponse&&const DeepCollectionEquality().equals(other._clients, _clients)&&(identical(other.counts, counts) || other.counts == counts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_clients),counts);

@override
String toString() {
  return 'ListOAuthClientsResponse(clients: $clients, counts: $counts)';
}


}

/// @nodoc
abstract mixin class _$ListOAuthClientsResponseCopyWith<$Res> implements $ListOAuthClientsResponseCopyWith<$Res> {
  factory _$ListOAuthClientsResponseCopyWith(_ListOAuthClientsResponse value, $Res Function(_ListOAuthClientsResponse) _then) = __$ListOAuthClientsResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'clients') List<OAuthClientSummary> clients,@JsonKey(name: 'counts') ListOAuthClientsResponseCounts counts
});


@override $ListOAuthClientsResponseCountsCopyWith<$Res> get counts;

}
/// @nodoc
class __$ListOAuthClientsResponseCopyWithImpl<$Res>
    implements _$ListOAuthClientsResponseCopyWith<$Res> {
  __$ListOAuthClientsResponseCopyWithImpl(this._self, this._then);

  final _ListOAuthClientsResponse _self;
  final $Res Function(_ListOAuthClientsResponse) _then;

/// Create a copy of ListOAuthClientsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clients = null,Object? counts = null,}) {
  return _then(_ListOAuthClientsResponse(
clients: null == clients ? _self._clients : clients // ignore: cast_nullable_to_non_nullable
as List<OAuthClientSummary>,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as ListOAuthClientsResponseCounts,
  ));
}

/// Create a copy of ListOAuthClientsResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListOAuthClientsResponseCountsCopyWith<$Res> get counts {
  
  return $ListOAuthClientsResponseCountsCopyWith<$Res>(_self.counts, (value) {
    return _then(_self.copyWith(counts: value));
  });
}
}


/// @nodoc
mixin _$OAuthClientSummary {

@JsonKey(name: 'client_id') String get clientId;@JsonKey(name: 'bound') bool get bound;@JsonKey(name: 'kv_status') String get kvStatus;@JsonKey(name: 'redirect_uris') List<String> get redirectUris;@JsonKey(name: 'active_grants') int get activeGrants;@JsonKey(name: 'has_non_expiring_grant') bool get hasNonExpiringGrant;@JsonKey(name: 'agent_id') String? get agentId;@JsonKey(name: 'agent_name') String? get agentName;@JsonKey(name: 'bound_at') DateTime? get boundAt;@JsonKey(name: 'client_name') String? get clientName;@JsonKey(name: 'token_endpoint_auth_method') String? get tokenEndpointAuthMethod;@JsonKey(name: 'registered_at') DateTime? get registeredAt;@JsonKey(name: 'earliest_grant_expires_at') DateTime? get earliestGrantExpiresAt;
/// Create a copy of OAuthClientSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OAuthClientSummaryCopyWith<OAuthClientSummary> get copyWith => _$OAuthClientSummaryCopyWithImpl<OAuthClientSummary>(this as OAuthClientSummary, _$identity);

  /// Serializes this OAuthClientSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OAuthClientSummary&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.bound, bound) || other.bound == bound)&&(identical(other.kvStatus, kvStatus) || other.kvStatus == kvStatus)&&const DeepCollectionEquality().equals(other.redirectUris, redirectUris)&&(identical(other.activeGrants, activeGrants) || other.activeGrants == activeGrants)&&(identical(other.hasNonExpiringGrant, hasNonExpiringGrant) || other.hasNonExpiringGrant == hasNonExpiringGrant)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.agentName, agentName) || other.agentName == agentName)&&(identical(other.boundAt, boundAt) || other.boundAt == boundAt)&&(identical(other.clientName, clientName) || other.clientName == clientName)&&(identical(other.tokenEndpointAuthMethod, tokenEndpointAuthMethod) || other.tokenEndpointAuthMethod == tokenEndpointAuthMethod)&&(identical(other.registeredAt, registeredAt) || other.registeredAt == registeredAt)&&(identical(other.earliestGrantExpiresAt, earliestGrantExpiresAt) || other.earliestGrantExpiresAt == earliestGrantExpiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientId,bound,kvStatus,const DeepCollectionEquality().hash(redirectUris),activeGrants,hasNonExpiringGrant,agentId,agentName,boundAt,clientName,tokenEndpointAuthMethod,registeredAt,earliestGrantExpiresAt);

@override
String toString() {
  return 'OAuthClientSummary(clientId: $clientId, bound: $bound, kvStatus: $kvStatus, redirectUris: $redirectUris, activeGrants: $activeGrants, hasNonExpiringGrant: $hasNonExpiringGrant, agentId: $agentId, agentName: $agentName, boundAt: $boundAt, clientName: $clientName, tokenEndpointAuthMethod: $tokenEndpointAuthMethod, registeredAt: $registeredAt, earliestGrantExpiresAt: $earliestGrantExpiresAt)';
}


}

/// @nodoc
abstract mixin class $OAuthClientSummaryCopyWith<$Res>  {
  factory $OAuthClientSummaryCopyWith(OAuthClientSummary value, $Res Function(OAuthClientSummary) _then) = _$OAuthClientSummaryCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'client_id') String clientId,@JsonKey(name: 'bound') bool bound,@JsonKey(name: 'kv_status') String kvStatus,@JsonKey(name: 'redirect_uris') List<String> redirectUris,@JsonKey(name: 'active_grants') int activeGrants,@JsonKey(name: 'has_non_expiring_grant') bool hasNonExpiringGrant,@JsonKey(name: 'agent_id') String? agentId,@JsonKey(name: 'agent_name') String? agentName,@JsonKey(name: 'bound_at') DateTime? boundAt,@JsonKey(name: 'client_name') String? clientName,@JsonKey(name: 'token_endpoint_auth_method') String? tokenEndpointAuthMethod,@JsonKey(name: 'registered_at') DateTime? registeredAt,@JsonKey(name: 'earliest_grant_expires_at') DateTime? earliestGrantExpiresAt
});




}
/// @nodoc
class _$OAuthClientSummaryCopyWithImpl<$Res>
    implements $OAuthClientSummaryCopyWith<$Res> {
  _$OAuthClientSummaryCopyWithImpl(this._self, this._then);

  final OAuthClientSummary _self;
  final $Res Function(OAuthClientSummary) _then;

/// Create a copy of OAuthClientSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientId = null,Object? bound = null,Object? kvStatus = null,Object? redirectUris = null,Object? activeGrants = null,Object? hasNonExpiringGrant = null,Object? agentId = freezed,Object? agentName = freezed,Object? boundAt = freezed,Object? clientName = freezed,Object? tokenEndpointAuthMethod = freezed,Object? registeredAt = freezed,Object? earliestGrantExpiresAt = freezed,}) {
  return _then(_self.copyWith(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,bound: null == bound ? _self.bound : bound // ignore: cast_nullable_to_non_nullable
as bool,kvStatus: null == kvStatus ? _self.kvStatus : kvStatus // ignore: cast_nullable_to_non_nullable
as String,redirectUris: null == redirectUris ? _self.redirectUris : redirectUris // ignore: cast_nullable_to_non_nullable
as List<String>,activeGrants: null == activeGrants ? _self.activeGrants : activeGrants // ignore: cast_nullable_to_non_nullable
as int,hasNonExpiringGrant: null == hasNonExpiringGrant ? _self.hasNonExpiringGrant : hasNonExpiringGrant // ignore: cast_nullable_to_non_nullable
as bool,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String?,agentName: freezed == agentName ? _self.agentName : agentName // ignore: cast_nullable_to_non_nullable
as String?,boundAt: freezed == boundAt ? _self.boundAt : boundAt // ignore: cast_nullable_to_non_nullable
as DateTime?,clientName: freezed == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String?,tokenEndpointAuthMethod: freezed == tokenEndpointAuthMethod ? _self.tokenEndpointAuthMethod : tokenEndpointAuthMethod // ignore: cast_nullable_to_non_nullable
as String?,registeredAt: freezed == registeredAt ? _self.registeredAt : registeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,earliestGrantExpiresAt: freezed == earliestGrantExpiresAt ? _self.earliestGrantExpiresAt : earliestGrantExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [OAuthClientSummary].
extension OAuthClientSummaryPatterns on OAuthClientSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OAuthClientSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OAuthClientSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OAuthClientSummary value)  $default,){
final _that = this;
switch (_that) {
case _OAuthClientSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OAuthClientSummary value)?  $default,){
final _that = this;
switch (_that) {
case _OAuthClientSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'client_id')  String clientId, @JsonKey(name: 'bound')  bool bound, @JsonKey(name: 'kv_status')  String kvStatus, @JsonKey(name: 'redirect_uris')  List<String> redirectUris, @JsonKey(name: 'active_grants')  int activeGrants, @JsonKey(name: 'has_non_expiring_grant')  bool hasNonExpiringGrant, @JsonKey(name: 'agent_id')  String? agentId, @JsonKey(name: 'agent_name')  String? agentName, @JsonKey(name: 'bound_at')  DateTime? boundAt, @JsonKey(name: 'client_name')  String? clientName, @JsonKey(name: 'token_endpoint_auth_method')  String? tokenEndpointAuthMethod, @JsonKey(name: 'registered_at')  DateTime? registeredAt, @JsonKey(name: 'earliest_grant_expires_at')  DateTime? earliestGrantExpiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OAuthClientSummary() when $default != null:
return $default(_that.clientId,_that.bound,_that.kvStatus,_that.redirectUris,_that.activeGrants,_that.hasNonExpiringGrant,_that.agentId,_that.agentName,_that.boundAt,_that.clientName,_that.tokenEndpointAuthMethod,_that.registeredAt,_that.earliestGrantExpiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'client_id')  String clientId, @JsonKey(name: 'bound')  bool bound, @JsonKey(name: 'kv_status')  String kvStatus, @JsonKey(name: 'redirect_uris')  List<String> redirectUris, @JsonKey(name: 'active_grants')  int activeGrants, @JsonKey(name: 'has_non_expiring_grant')  bool hasNonExpiringGrant, @JsonKey(name: 'agent_id')  String? agentId, @JsonKey(name: 'agent_name')  String? agentName, @JsonKey(name: 'bound_at')  DateTime? boundAt, @JsonKey(name: 'client_name')  String? clientName, @JsonKey(name: 'token_endpoint_auth_method')  String? tokenEndpointAuthMethod, @JsonKey(name: 'registered_at')  DateTime? registeredAt, @JsonKey(name: 'earliest_grant_expires_at')  DateTime? earliestGrantExpiresAt)  $default,) {final _that = this;
switch (_that) {
case _OAuthClientSummary():
return $default(_that.clientId,_that.bound,_that.kvStatus,_that.redirectUris,_that.activeGrants,_that.hasNonExpiringGrant,_that.agentId,_that.agentName,_that.boundAt,_that.clientName,_that.tokenEndpointAuthMethod,_that.registeredAt,_that.earliestGrantExpiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'client_id')  String clientId, @JsonKey(name: 'bound')  bool bound, @JsonKey(name: 'kv_status')  String kvStatus, @JsonKey(name: 'redirect_uris')  List<String> redirectUris, @JsonKey(name: 'active_grants')  int activeGrants, @JsonKey(name: 'has_non_expiring_grant')  bool hasNonExpiringGrant, @JsonKey(name: 'agent_id')  String? agentId, @JsonKey(name: 'agent_name')  String? agentName, @JsonKey(name: 'bound_at')  DateTime? boundAt, @JsonKey(name: 'client_name')  String? clientName, @JsonKey(name: 'token_endpoint_auth_method')  String? tokenEndpointAuthMethod, @JsonKey(name: 'registered_at')  DateTime? registeredAt, @JsonKey(name: 'earliest_grant_expires_at')  DateTime? earliestGrantExpiresAt)?  $default,) {final _that = this;
switch (_that) {
case _OAuthClientSummary() when $default != null:
return $default(_that.clientId,_that.bound,_that.kvStatus,_that.redirectUris,_that.activeGrants,_that.hasNonExpiringGrant,_that.agentId,_that.agentName,_that.boundAt,_that.clientName,_that.tokenEndpointAuthMethod,_that.registeredAt,_that.earliestGrantExpiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OAuthClientSummary implements OAuthClientSummary {
  const _OAuthClientSummary({@JsonKey(name: 'client_id') required this.clientId, @JsonKey(name: 'bound') required this.bound, @JsonKey(name: 'kv_status') required this.kvStatus, @JsonKey(name: 'redirect_uris') required final  List<String> redirectUris, @JsonKey(name: 'active_grants') required this.activeGrants, @JsonKey(name: 'has_non_expiring_grant') required this.hasNonExpiringGrant, @JsonKey(name: 'agent_id') this.agentId, @JsonKey(name: 'agent_name') this.agentName, @JsonKey(name: 'bound_at') this.boundAt, @JsonKey(name: 'client_name') this.clientName, @JsonKey(name: 'token_endpoint_auth_method') this.tokenEndpointAuthMethod, @JsonKey(name: 'registered_at') this.registeredAt, @JsonKey(name: 'earliest_grant_expires_at') this.earliestGrantExpiresAt}): _redirectUris = redirectUris;
  factory _OAuthClientSummary.fromJson(Map<String, dynamic> json) => _$OAuthClientSummaryFromJson(json);

@override@JsonKey(name: 'client_id') final  String clientId;
@override@JsonKey(name: 'bound') final  bool bound;
@override@JsonKey(name: 'kv_status') final  String kvStatus;
 final  List<String> _redirectUris;
@override@JsonKey(name: 'redirect_uris') List<String> get redirectUris {
  if (_redirectUris is EqualUnmodifiableListView) return _redirectUris;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_redirectUris);
}

@override@JsonKey(name: 'active_grants') final  int activeGrants;
@override@JsonKey(name: 'has_non_expiring_grant') final  bool hasNonExpiringGrant;
@override@JsonKey(name: 'agent_id') final  String? agentId;
@override@JsonKey(name: 'agent_name') final  String? agentName;
@override@JsonKey(name: 'bound_at') final  DateTime? boundAt;
@override@JsonKey(name: 'client_name') final  String? clientName;
@override@JsonKey(name: 'token_endpoint_auth_method') final  String? tokenEndpointAuthMethod;
@override@JsonKey(name: 'registered_at') final  DateTime? registeredAt;
@override@JsonKey(name: 'earliest_grant_expires_at') final  DateTime? earliestGrantExpiresAt;

/// Create a copy of OAuthClientSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OAuthClientSummaryCopyWith<_OAuthClientSummary> get copyWith => __$OAuthClientSummaryCopyWithImpl<_OAuthClientSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OAuthClientSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OAuthClientSummary&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.bound, bound) || other.bound == bound)&&(identical(other.kvStatus, kvStatus) || other.kvStatus == kvStatus)&&const DeepCollectionEquality().equals(other._redirectUris, _redirectUris)&&(identical(other.activeGrants, activeGrants) || other.activeGrants == activeGrants)&&(identical(other.hasNonExpiringGrant, hasNonExpiringGrant) || other.hasNonExpiringGrant == hasNonExpiringGrant)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.agentName, agentName) || other.agentName == agentName)&&(identical(other.boundAt, boundAt) || other.boundAt == boundAt)&&(identical(other.clientName, clientName) || other.clientName == clientName)&&(identical(other.tokenEndpointAuthMethod, tokenEndpointAuthMethod) || other.tokenEndpointAuthMethod == tokenEndpointAuthMethod)&&(identical(other.registeredAt, registeredAt) || other.registeredAt == registeredAt)&&(identical(other.earliestGrantExpiresAt, earliestGrantExpiresAt) || other.earliestGrantExpiresAt == earliestGrantExpiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientId,bound,kvStatus,const DeepCollectionEquality().hash(_redirectUris),activeGrants,hasNonExpiringGrant,agentId,agentName,boundAt,clientName,tokenEndpointAuthMethod,registeredAt,earliestGrantExpiresAt);

@override
String toString() {
  return 'OAuthClientSummary(clientId: $clientId, bound: $bound, kvStatus: $kvStatus, redirectUris: $redirectUris, activeGrants: $activeGrants, hasNonExpiringGrant: $hasNonExpiringGrant, agentId: $agentId, agentName: $agentName, boundAt: $boundAt, clientName: $clientName, tokenEndpointAuthMethod: $tokenEndpointAuthMethod, registeredAt: $registeredAt, earliestGrantExpiresAt: $earliestGrantExpiresAt)';
}


}

/// @nodoc
abstract mixin class _$OAuthClientSummaryCopyWith<$Res> implements $OAuthClientSummaryCopyWith<$Res> {
  factory _$OAuthClientSummaryCopyWith(_OAuthClientSummary value, $Res Function(_OAuthClientSummary) _then) = __$OAuthClientSummaryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'client_id') String clientId,@JsonKey(name: 'bound') bool bound,@JsonKey(name: 'kv_status') String kvStatus,@JsonKey(name: 'redirect_uris') List<String> redirectUris,@JsonKey(name: 'active_grants') int activeGrants,@JsonKey(name: 'has_non_expiring_grant') bool hasNonExpiringGrant,@JsonKey(name: 'agent_id') String? agentId,@JsonKey(name: 'agent_name') String? agentName,@JsonKey(name: 'bound_at') DateTime? boundAt,@JsonKey(name: 'client_name') String? clientName,@JsonKey(name: 'token_endpoint_auth_method') String? tokenEndpointAuthMethod,@JsonKey(name: 'registered_at') DateTime? registeredAt,@JsonKey(name: 'earliest_grant_expires_at') DateTime? earliestGrantExpiresAt
});




}
/// @nodoc
class __$OAuthClientSummaryCopyWithImpl<$Res>
    implements _$OAuthClientSummaryCopyWith<$Res> {
  __$OAuthClientSummaryCopyWithImpl(this._self, this._then);

  final _OAuthClientSummary _self;
  final $Res Function(_OAuthClientSummary) _then;

/// Create a copy of OAuthClientSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientId = null,Object? bound = null,Object? kvStatus = null,Object? redirectUris = null,Object? activeGrants = null,Object? hasNonExpiringGrant = null,Object? agentId = freezed,Object? agentName = freezed,Object? boundAt = freezed,Object? clientName = freezed,Object? tokenEndpointAuthMethod = freezed,Object? registeredAt = freezed,Object? earliestGrantExpiresAt = freezed,}) {
  return _then(_OAuthClientSummary(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,bound: null == bound ? _self.bound : bound // ignore: cast_nullable_to_non_nullable
as bool,kvStatus: null == kvStatus ? _self.kvStatus : kvStatus // ignore: cast_nullable_to_non_nullable
as String,redirectUris: null == redirectUris ? _self._redirectUris : redirectUris // ignore: cast_nullable_to_non_nullable
as List<String>,activeGrants: null == activeGrants ? _self.activeGrants : activeGrants // ignore: cast_nullable_to_non_nullable
as int,hasNonExpiringGrant: null == hasNonExpiringGrant ? _self.hasNonExpiringGrant : hasNonExpiringGrant // ignore: cast_nullable_to_non_nullable
as bool,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String?,agentName: freezed == agentName ? _self.agentName : agentName // ignore: cast_nullable_to_non_nullable
as String?,boundAt: freezed == boundAt ? _self.boundAt : boundAt // ignore: cast_nullable_to_non_nullable
as DateTime?,clientName: freezed == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String?,tokenEndpointAuthMethod: freezed == tokenEndpointAuthMethod ? _self.tokenEndpointAuthMethod : tokenEndpointAuthMethod // ignore: cast_nullable_to_non_nullable
as String?,registeredAt: freezed == registeredAt ? _self.registeredAt : registeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,earliestGrantExpiresAt: freezed == earliestGrantExpiresAt ? _self.earliestGrantExpiresAt : earliestGrantExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$ListOAuthClientsResponseCounts {

@JsonKey(name: 'total') int get total;@JsonKey(name: 'bound') int get bound;@JsonKey(name: 'unbound') int get unbound;@JsonKey(name: 'expired_in_kv') int get expiredInKv;
/// Create a copy of ListOAuthClientsResponseCounts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListOAuthClientsResponseCountsCopyWith<ListOAuthClientsResponseCounts> get copyWith => _$ListOAuthClientsResponseCountsCopyWithImpl<ListOAuthClientsResponseCounts>(this as ListOAuthClientsResponseCounts, _$identity);

  /// Serializes this ListOAuthClientsResponseCounts to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListOAuthClientsResponseCounts&&(identical(other.total, total) || other.total == total)&&(identical(other.bound, bound) || other.bound == bound)&&(identical(other.unbound, unbound) || other.unbound == unbound)&&(identical(other.expiredInKv, expiredInKv) || other.expiredInKv == expiredInKv));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,total,bound,unbound,expiredInKv);

@override
String toString() {
  return 'ListOAuthClientsResponseCounts(total: $total, bound: $bound, unbound: $unbound, expiredInKv: $expiredInKv)';
}


}

/// @nodoc
abstract mixin class $ListOAuthClientsResponseCountsCopyWith<$Res>  {
  factory $ListOAuthClientsResponseCountsCopyWith(ListOAuthClientsResponseCounts value, $Res Function(ListOAuthClientsResponseCounts) _then) = _$ListOAuthClientsResponseCountsCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'total') int total,@JsonKey(name: 'bound') int bound,@JsonKey(name: 'unbound') int unbound,@JsonKey(name: 'expired_in_kv') int expiredInKv
});




}
/// @nodoc
class _$ListOAuthClientsResponseCountsCopyWithImpl<$Res>
    implements $ListOAuthClientsResponseCountsCopyWith<$Res> {
  _$ListOAuthClientsResponseCountsCopyWithImpl(this._self, this._then);

  final ListOAuthClientsResponseCounts _self;
  final $Res Function(ListOAuthClientsResponseCounts) _then;

/// Create a copy of ListOAuthClientsResponseCounts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? bound = null,Object? unbound = null,Object? expiredInKv = null,}) {
  return _then(_self.copyWith(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,bound: null == bound ? _self.bound : bound // ignore: cast_nullable_to_non_nullable
as int,unbound: null == unbound ? _self.unbound : unbound // ignore: cast_nullable_to_non_nullable
as int,expiredInKv: null == expiredInKv ? _self.expiredInKv : expiredInKv // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ListOAuthClientsResponseCounts].
extension ListOAuthClientsResponseCountsPatterns on ListOAuthClientsResponseCounts {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListOAuthClientsResponseCounts value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListOAuthClientsResponseCounts() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListOAuthClientsResponseCounts value)  $default,){
final _that = this;
switch (_that) {
case _ListOAuthClientsResponseCounts():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListOAuthClientsResponseCounts value)?  $default,){
final _that = this;
switch (_that) {
case _ListOAuthClientsResponseCounts() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'total')  int total, @JsonKey(name: 'bound')  int bound, @JsonKey(name: 'unbound')  int unbound, @JsonKey(name: 'expired_in_kv')  int expiredInKv)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListOAuthClientsResponseCounts() when $default != null:
return $default(_that.total,_that.bound,_that.unbound,_that.expiredInKv);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'total')  int total, @JsonKey(name: 'bound')  int bound, @JsonKey(name: 'unbound')  int unbound, @JsonKey(name: 'expired_in_kv')  int expiredInKv)  $default,) {final _that = this;
switch (_that) {
case _ListOAuthClientsResponseCounts():
return $default(_that.total,_that.bound,_that.unbound,_that.expiredInKv);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'total')  int total, @JsonKey(name: 'bound')  int bound, @JsonKey(name: 'unbound')  int unbound, @JsonKey(name: 'expired_in_kv')  int expiredInKv)?  $default,) {final _that = this;
switch (_that) {
case _ListOAuthClientsResponseCounts() when $default != null:
return $default(_that.total,_that.bound,_that.unbound,_that.expiredInKv);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListOAuthClientsResponseCounts implements ListOAuthClientsResponseCounts {
  const _ListOAuthClientsResponseCounts({@JsonKey(name: 'total') required this.total, @JsonKey(name: 'bound') required this.bound, @JsonKey(name: 'unbound') required this.unbound, @JsonKey(name: 'expired_in_kv') required this.expiredInKv});
  factory _ListOAuthClientsResponseCounts.fromJson(Map<String, dynamic> json) => _$ListOAuthClientsResponseCountsFromJson(json);

@override@JsonKey(name: 'total') final  int total;
@override@JsonKey(name: 'bound') final  int bound;
@override@JsonKey(name: 'unbound') final  int unbound;
@override@JsonKey(name: 'expired_in_kv') final  int expiredInKv;

/// Create a copy of ListOAuthClientsResponseCounts
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListOAuthClientsResponseCountsCopyWith<_ListOAuthClientsResponseCounts> get copyWith => __$ListOAuthClientsResponseCountsCopyWithImpl<_ListOAuthClientsResponseCounts>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListOAuthClientsResponseCountsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListOAuthClientsResponseCounts&&(identical(other.total, total) || other.total == total)&&(identical(other.bound, bound) || other.bound == bound)&&(identical(other.unbound, unbound) || other.unbound == unbound)&&(identical(other.expiredInKv, expiredInKv) || other.expiredInKv == expiredInKv));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,total,bound,unbound,expiredInKv);

@override
String toString() {
  return 'ListOAuthClientsResponseCounts(total: $total, bound: $bound, unbound: $unbound, expiredInKv: $expiredInKv)';
}


}

/// @nodoc
abstract mixin class _$ListOAuthClientsResponseCountsCopyWith<$Res> implements $ListOAuthClientsResponseCountsCopyWith<$Res> {
  factory _$ListOAuthClientsResponseCountsCopyWith(_ListOAuthClientsResponseCounts value, $Res Function(_ListOAuthClientsResponseCounts) _then) = __$ListOAuthClientsResponseCountsCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'total') int total,@JsonKey(name: 'bound') int bound,@JsonKey(name: 'unbound') int unbound,@JsonKey(name: 'expired_in_kv') int expiredInKv
});




}
/// @nodoc
class __$ListOAuthClientsResponseCountsCopyWithImpl<$Res>
    implements _$ListOAuthClientsResponseCountsCopyWith<$Res> {
  __$ListOAuthClientsResponseCountsCopyWithImpl(this._self, this._then);

  final _ListOAuthClientsResponseCounts _self;
  final $Res Function(_ListOAuthClientsResponseCounts) _then;

/// Create a copy of ListOAuthClientsResponseCounts
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? bound = null,Object? unbound = null,Object? expiredInKv = null,}) {
  return _then(_ListOAuthClientsResponseCounts(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,bound: null == bound ? _self.bound : bound // ignore: cast_nullable_to_non_nullable
as int,unbound: null == unbound ? _self.unbound : unbound // ignore: cast_nullable_to_non_nullable
as int,expiredInKv: null == expiredInKv ? _self.expiredInKv : expiredInKv // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ListVersionsResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'current_ver') int get currentVer;@JsonKey(name: 'versions') List<VersionListing> get versions;
/// Create a copy of ListVersionsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListVersionsResponseCopyWith<ListVersionsResponse> get copyWith => _$ListVersionsResponseCopyWithImpl<ListVersionsResponse>(this as ListVersionsResponse, _$identity);

  /// Serializes this ListVersionsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListVersionsResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.currentVer, currentVer) || other.currentVer == currentVer)&&const DeepCollectionEquality().equals(other.versions, versions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,currentVer,const DeepCollectionEquality().hash(versions));

@override
String toString() {
  return 'ListVersionsResponse(publicId: $publicId, currentVer: $currentVer, versions: $versions)';
}


}

/// @nodoc
abstract mixin class $ListVersionsResponseCopyWith<$Res>  {
  factory $ListVersionsResponseCopyWith(ListVersionsResponse value, $Res Function(ListVersionsResponse) _then) = _$ListVersionsResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'current_ver') int currentVer,@JsonKey(name: 'versions') List<VersionListing> versions
});




}
/// @nodoc
class _$ListVersionsResponseCopyWithImpl<$Res>
    implements $ListVersionsResponseCopyWith<$Res> {
  _$ListVersionsResponseCopyWithImpl(this._self, this._then);

  final ListVersionsResponse _self;
  final $Res Function(ListVersionsResponse) _then;

/// Create a copy of ListVersionsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? currentVer = null,Object? versions = null,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,currentVer: null == currentVer ? _self.currentVer : currentVer // ignore: cast_nullable_to_non_nullable
as int,versions: null == versions ? _self.versions : versions // ignore: cast_nullable_to_non_nullable
as List<VersionListing>,
  ));
}

}


/// Adds pattern-matching-related methods to [ListVersionsResponse].
extension ListVersionsResponsePatterns on ListVersionsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListVersionsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListVersionsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListVersionsResponse value)  $default,){
final _that = this;
switch (_that) {
case _ListVersionsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListVersionsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ListVersionsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'current_ver')  int currentVer, @JsonKey(name: 'versions')  List<VersionListing> versions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListVersionsResponse() when $default != null:
return $default(_that.publicId,_that.currentVer,_that.versions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'current_ver')  int currentVer, @JsonKey(name: 'versions')  List<VersionListing> versions)  $default,) {final _that = this;
switch (_that) {
case _ListVersionsResponse():
return $default(_that.publicId,_that.currentVer,_that.versions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'current_ver')  int currentVer, @JsonKey(name: 'versions')  List<VersionListing> versions)?  $default,) {final _that = this;
switch (_that) {
case _ListVersionsResponse() when $default != null:
return $default(_that.publicId,_that.currentVer,_that.versions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListVersionsResponse implements ListVersionsResponse {
  const _ListVersionsResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'current_ver') required this.currentVer, @JsonKey(name: 'versions') required final  List<VersionListing> versions}): _versions = versions;
  factory _ListVersionsResponse.fromJson(Map<String, dynamic> json) => _$ListVersionsResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'current_ver') final  int currentVer;
 final  List<VersionListing> _versions;
@override@JsonKey(name: 'versions') List<VersionListing> get versions {
  if (_versions is EqualUnmodifiableListView) return _versions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_versions);
}


/// Create a copy of ListVersionsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListVersionsResponseCopyWith<_ListVersionsResponse> get copyWith => __$ListVersionsResponseCopyWithImpl<_ListVersionsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListVersionsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListVersionsResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.currentVer, currentVer) || other.currentVer == currentVer)&&const DeepCollectionEquality().equals(other._versions, _versions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,currentVer,const DeepCollectionEquality().hash(_versions));

@override
String toString() {
  return 'ListVersionsResponse(publicId: $publicId, currentVer: $currentVer, versions: $versions)';
}


}

/// @nodoc
abstract mixin class _$ListVersionsResponseCopyWith<$Res> implements $ListVersionsResponseCopyWith<$Res> {
  factory _$ListVersionsResponseCopyWith(_ListVersionsResponse value, $Res Function(_ListVersionsResponse) _then) = __$ListVersionsResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'current_ver') int currentVer,@JsonKey(name: 'versions') List<VersionListing> versions
});




}
/// @nodoc
class __$ListVersionsResponseCopyWithImpl<$Res>
    implements _$ListVersionsResponseCopyWith<$Res> {
  __$ListVersionsResponseCopyWithImpl(this._self, this._then);

  final _ListVersionsResponse _self;
  final $Res Function(_ListVersionsResponse) _then;

/// Create a copy of ListVersionsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? currentVer = null,Object? versions = null,}) {
  return _then(_ListVersionsResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,currentVer: null == currentVer ? _self.currentVer : currentVer // ignore: cast_nullable_to_non_nullable
as int,versions: null == versions ? _self._versions : versions // ignore: cast_nullable_to_non_nullable
as List<VersionListing>,
  ));
}


}


/// @nodoc
mixin _$VersionListing {

@JsonKey(name: 'version_no') int get versionNo;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'size_bytes') int get sizeBytes;@JsonKey(name: 'sanitizer_v') String get sanitizerV;@JsonKey(name: 'source_format') String get sourceFormat;@JsonKey(name: 'script_profile') String get scriptProfile;@JsonKey(name: 'is_current') bool get isCurrent;@JsonKey(name: 'is_published') bool get isPublished;@JsonKey(name: 'source_present') bool get sourcePresent;@JsonKey(name: 'author_kind') String get authorKind;@JsonKey(name: 'source_size_bytes') int? get sourceSizeBytes;@JsonKey(name: 'title') String? get title;@JsonKey(name: 'source_sha256') String? get sourceSha256;@JsonKey(name: 'author_id') String? get authorId;@JsonKey(name: 'author_name') String? get authorName;@JsonKey(name: 'author_client_id') String? get authorClientId;
/// Create a copy of VersionListing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VersionListingCopyWith<VersionListing> get copyWith => _$VersionListingCopyWithImpl<VersionListing>(this as VersionListing, _$identity);

  /// Serializes this VersionListing to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VersionListing&&(identical(other.versionNo, versionNo) || other.versionNo == versionNo)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.sanitizerV, sanitizerV) || other.sanitizerV == sanitizerV)&&(identical(other.sourceFormat, sourceFormat) || other.sourceFormat == sourceFormat)&&(identical(other.scriptProfile, scriptProfile) || other.scriptProfile == scriptProfile)&&(identical(other.isCurrent, isCurrent) || other.isCurrent == isCurrent)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished)&&(identical(other.sourcePresent, sourcePresent) || other.sourcePresent == sourcePresent)&&(identical(other.authorKind, authorKind) || other.authorKind == authorKind)&&(identical(other.sourceSizeBytes, sourceSizeBytes) || other.sourceSizeBytes == sourceSizeBytes)&&(identical(other.title, title) || other.title == title)&&(identical(other.sourceSha256, sourceSha256) || other.sourceSha256 == sourceSha256)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.authorClientId, authorClientId) || other.authorClientId == authorClientId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,versionNo,createdAt,sizeBytes,sanitizerV,sourceFormat,scriptProfile,isCurrent,isPublished,sourcePresent,authorKind,sourceSizeBytes,title,sourceSha256,authorId,authorName,authorClientId);

@override
String toString() {
  return 'VersionListing(versionNo: $versionNo, createdAt: $createdAt, sizeBytes: $sizeBytes, sanitizerV: $sanitizerV, sourceFormat: $sourceFormat, scriptProfile: $scriptProfile, isCurrent: $isCurrent, isPublished: $isPublished, sourcePresent: $sourcePresent, authorKind: $authorKind, sourceSizeBytes: $sourceSizeBytes, title: $title, sourceSha256: $sourceSha256, authorId: $authorId, authorName: $authorName, authorClientId: $authorClientId)';
}


}

/// @nodoc
abstract mixin class $VersionListingCopyWith<$Res>  {
  factory $VersionListingCopyWith(VersionListing value, $Res Function(VersionListing) _then) = _$VersionListingCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'version_no') int versionNo,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'size_bytes') int sizeBytes,@JsonKey(name: 'sanitizer_v') String sanitizerV,@JsonKey(name: 'source_format') String sourceFormat,@JsonKey(name: 'script_profile') String scriptProfile,@JsonKey(name: 'is_current') bool isCurrent,@JsonKey(name: 'is_published') bool isPublished,@JsonKey(name: 'source_present') bool sourcePresent,@JsonKey(name: 'author_kind') String authorKind,@JsonKey(name: 'source_size_bytes') int? sourceSizeBytes,@JsonKey(name: 'title') String? title,@JsonKey(name: 'source_sha256') String? sourceSha256,@JsonKey(name: 'author_id') String? authorId,@JsonKey(name: 'author_name') String? authorName,@JsonKey(name: 'author_client_id') String? authorClientId
});




}
/// @nodoc
class _$VersionListingCopyWithImpl<$Res>
    implements $VersionListingCopyWith<$Res> {
  _$VersionListingCopyWithImpl(this._self, this._then);

  final VersionListing _self;
  final $Res Function(VersionListing) _then;

/// Create a copy of VersionListing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? versionNo = null,Object? createdAt = null,Object? sizeBytes = null,Object? sanitizerV = null,Object? sourceFormat = null,Object? scriptProfile = null,Object? isCurrent = null,Object? isPublished = null,Object? sourcePresent = null,Object? authorKind = null,Object? sourceSizeBytes = freezed,Object? title = freezed,Object? sourceSha256 = freezed,Object? authorId = freezed,Object? authorName = freezed,Object? authorClientId = freezed,}) {
  return _then(_self.copyWith(
versionNo: null == versionNo ? _self.versionNo : versionNo // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sanitizerV: null == sanitizerV ? _self.sanitizerV : sanitizerV // ignore: cast_nullable_to_non_nullable
as String,sourceFormat: null == sourceFormat ? _self.sourceFormat : sourceFormat // ignore: cast_nullable_to_non_nullable
as String,scriptProfile: null == scriptProfile ? _self.scriptProfile : scriptProfile // ignore: cast_nullable_to_non_nullable
as String,isCurrent: null == isCurrent ? _self.isCurrent : isCurrent // ignore: cast_nullable_to_non_nullable
as bool,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,sourcePresent: null == sourcePresent ? _self.sourcePresent : sourcePresent // ignore: cast_nullable_to_non_nullable
as bool,authorKind: null == authorKind ? _self.authorKind : authorKind // ignore: cast_nullable_to_non_nullable
as String,sourceSizeBytes: freezed == sourceSizeBytes ? _self.sourceSizeBytes : sourceSizeBytes // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,sourceSha256: freezed == sourceSha256 ? _self.sourceSha256 : sourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,authorId: freezed == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String?,authorName: freezed == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String?,authorClientId: freezed == authorClientId ? _self.authorClientId : authorClientId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [VersionListing].
extension VersionListingPatterns on VersionListing {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VersionListing value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VersionListing() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VersionListing value)  $default,){
final _that = this;
switch (_that) {
case _VersionListing():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VersionListing value)?  $default,){
final _that = this;
switch (_that) {
case _VersionListing() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'version_no')  int versionNo, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'size_bytes')  int sizeBytes, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'source_format')  String sourceFormat, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'is_current')  bool isCurrent, @JsonKey(name: 'is_published')  bool isPublished, @JsonKey(name: 'source_present')  bool sourcePresent, @JsonKey(name: 'author_kind')  String authorKind, @JsonKey(name: 'source_size_bytes')  int? sourceSizeBytes, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'source_sha256')  String? sourceSha256, @JsonKey(name: 'author_id')  String? authorId, @JsonKey(name: 'author_name')  String? authorName, @JsonKey(name: 'author_client_id')  String? authorClientId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VersionListing() when $default != null:
return $default(_that.versionNo,_that.createdAt,_that.sizeBytes,_that.sanitizerV,_that.sourceFormat,_that.scriptProfile,_that.isCurrent,_that.isPublished,_that.sourcePresent,_that.authorKind,_that.sourceSizeBytes,_that.title,_that.sourceSha256,_that.authorId,_that.authorName,_that.authorClientId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'version_no')  int versionNo, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'size_bytes')  int sizeBytes, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'source_format')  String sourceFormat, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'is_current')  bool isCurrent, @JsonKey(name: 'is_published')  bool isPublished, @JsonKey(name: 'source_present')  bool sourcePresent, @JsonKey(name: 'author_kind')  String authorKind, @JsonKey(name: 'source_size_bytes')  int? sourceSizeBytes, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'source_sha256')  String? sourceSha256, @JsonKey(name: 'author_id')  String? authorId, @JsonKey(name: 'author_name')  String? authorName, @JsonKey(name: 'author_client_id')  String? authorClientId)  $default,) {final _that = this;
switch (_that) {
case _VersionListing():
return $default(_that.versionNo,_that.createdAt,_that.sizeBytes,_that.sanitizerV,_that.sourceFormat,_that.scriptProfile,_that.isCurrent,_that.isPublished,_that.sourcePresent,_that.authorKind,_that.sourceSizeBytes,_that.title,_that.sourceSha256,_that.authorId,_that.authorName,_that.authorClientId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'version_no')  int versionNo, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'size_bytes')  int sizeBytes, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'source_format')  String sourceFormat, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'is_current')  bool isCurrent, @JsonKey(name: 'is_published')  bool isPublished, @JsonKey(name: 'source_present')  bool sourcePresent, @JsonKey(name: 'author_kind')  String authorKind, @JsonKey(name: 'source_size_bytes')  int? sourceSizeBytes, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'source_sha256')  String? sourceSha256, @JsonKey(name: 'author_id')  String? authorId, @JsonKey(name: 'author_name')  String? authorName, @JsonKey(name: 'author_client_id')  String? authorClientId)?  $default,) {final _that = this;
switch (_that) {
case _VersionListing() when $default != null:
return $default(_that.versionNo,_that.createdAt,_that.sizeBytes,_that.sanitizerV,_that.sourceFormat,_that.scriptProfile,_that.isCurrent,_that.isPublished,_that.sourcePresent,_that.authorKind,_that.sourceSizeBytes,_that.title,_that.sourceSha256,_that.authorId,_that.authorName,_that.authorClientId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VersionListing implements VersionListing {
  const _VersionListing({@JsonKey(name: 'version_no') required this.versionNo, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'size_bytes') required this.sizeBytes, @JsonKey(name: 'sanitizer_v') required this.sanitizerV, @JsonKey(name: 'source_format') required this.sourceFormat, @JsonKey(name: 'script_profile') required this.scriptProfile, @JsonKey(name: 'is_current') required this.isCurrent, @JsonKey(name: 'is_published') required this.isPublished, @JsonKey(name: 'source_present') required this.sourcePresent, @JsonKey(name: 'author_kind') required this.authorKind, @JsonKey(name: 'source_size_bytes') this.sourceSizeBytes, @JsonKey(name: 'title') this.title, @JsonKey(name: 'source_sha256') this.sourceSha256, @JsonKey(name: 'author_id') this.authorId, @JsonKey(name: 'author_name') this.authorName, @JsonKey(name: 'author_client_id') this.authorClientId});
  factory _VersionListing.fromJson(Map<String, dynamic> json) => _$VersionListingFromJson(json);

@override@JsonKey(name: 'version_no') final  int versionNo;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'size_bytes') final  int sizeBytes;
@override@JsonKey(name: 'sanitizer_v') final  String sanitizerV;
@override@JsonKey(name: 'source_format') final  String sourceFormat;
@override@JsonKey(name: 'script_profile') final  String scriptProfile;
@override@JsonKey(name: 'is_current') final  bool isCurrent;
@override@JsonKey(name: 'is_published') final  bool isPublished;
@override@JsonKey(name: 'source_present') final  bool sourcePresent;
@override@JsonKey(name: 'author_kind') final  String authorKind;
@override@JsonKey(name: 'source_size_bytes') final  int? sourceSizeBytes;
@override@JsonKey(name: 'title') final  String? title;
@override@JsonKey(name: 'source_sha256') final  String? sourceSha256;
@override@JsonKey(name: 'author_id') final  String? authorId;
@override@JsonKey(name: 'author_name') final  String? authorName;
@override@JsonKey(name: 'author_client_id') final  String? authorClientId;

/// Create a copy of VersionListing
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VersionListingCopyWith<_VersionListing> get copyWith => __$VersionListingCopyWithImpl<_VersionListing>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VersionListingToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VersionListing&&(identical(other.versionNo, versionNo) || other.versionNo == versionNo)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.sanitizerV, sanitizerV) || other.sanitizerV == sanitizerV)&&(identical(other.sourceFormat, sourceFormat) || other.sourceFormat == sourceFormat)&&(identical(other.scriptProfile, scriptProfile) || other.scriptProfile == scriptProfile)&&(identical(other.isCurrent, isCurrent) || other.isCurrent == isCurrent)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished)&&(identical(other.sourcePresent, sourcePresent) || other.sourcePresent == sourcePresent)&&(identical(other.authorKind, authorKind) || other.authorKind == authorKind)&&(identical(other.sourceSizeBytes, sourceSizeBytes) || other.sourceSizeBytes == sourceSizeBytes)&&(identical(other.title, title) || other.title == title)&&(identical(other.sourceSha256, sourceSha256) || other.sourceSha256 == sourceSha256)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.authorClientId, authorClientId) || other.authorClientId == authorClientId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,versionNo,createdAt,sizeBytes,sanitizerV,sourceFormat,scriptProfile,isCurrent,isPublished,sourcePresent,authorKind,sourceSizeBytes,title,sourceSha256,authorId,authorName,authorClientId);

@override
String toString() {
  return 'VersionListing(versionNo: $versionNo, createdAt: $createdAt, sizeBytes: $sizeBytes, sanitizerV: $sanitizerV, sourceFormat: $sourceFormat, scriptProfile: $scriptProfile, isCurrent: $isCurrent, isPublished: $isPublished, sourcePresent: $sourcePresent, authorKind: $authorKind, sourceSizeBytes: $sourceSizeBytes, title: $title, sourceSha256: $sourceSha256, authorId: $authorId, authorName: $authorName, authorClientId: $authorClientId)';
}


}

/// @nodoc
abstract mixin class _$VersionListingCopyWith<$Res> implements $VersionListingCopyWith<$Res> {
  factory _$VersionListingCopyWith(_VersionListing value, $Res Function(_VersionListing) _then) = __$VersionListingCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'version_no') int versionNo,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'size_bytes') int sizeBytes,@JsonKey(name: 'sanitizer_v') String sanitizerV,@JsonKey(name: 'source_format') String sourceFormat,@JsonKey(name: 'script_profile') String scriptProfile,@JsonKey(name: 'is_current') bool isCurrent,@JsonKey(name: 'is_published') bool isPublished,@JsonKey(name: 'source_present') bool sourcePresent,@JsonKey(name: 'author_kind') String authorKind,@JsonKey(name: 'source_size_bytes') int? sourceSizeBytes,@JsonKey(name: 'title') String? title,@JsonKey(name: 'source_sha256') String? sourceSha256,@JsonKey(name: 'author_id') String? authorId,@JsonKey(name: 'author_name') String? authorName,@JsonKey(name: 'author_client_id') String? authorClientId
});




}
/// @nodoc
class __$VersionListingCopyWithImpl<$Res>
    implements _$VersionListingCopyWith<$Res> {
  __$VersionListingCopyWithImpl(this._self, this._then);

  final _VersionListing _self;
  final $Res Function(_VersionListing) _then;

/// Create a copy of VersionListing
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? versionNo = null,Object? createdAt = null,Object? sizeBytes = null,Object? sanitizerV = null,Object? sourceFormat = null,Object? scriptProfile = null,Object? isCurrent = null,Object? isPublished = null,Object? sourcePresent = null,Object? authorKind = null,Object? sourceSizeBytes = freezed,Object? title = freezed,Object? sourceSha256 = freezed,Object? authorId = freezed,Object? authorName = freezed,Object? authorClientId = freezed,}) {
  return _then(_VersionListing(
versionNo: null == versionNo ? _self.versionNo : versionNo // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sanitizerV: null == sanitizerV ? _self.sanitizerV : sanitizerV // ignore: cast_nullable_to_non_nullable
as String,sourceFormat: null == sourceFormat ? _self.sourceFormat : sourceFormat // ignore: cast_nullable_to_non_nullable
as String,scriptProfile: null == scriptProfile ? _self.scriptProfile : scriptProfile // ignore: cast_nullable_to_non_nullable
as String,isCurrent: null == isCurrent ? _self.isCurrent : isCurrent // ignore: cast_nullable_to_non_nullable
as bool,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,sourcePresent: null == sourcePresent ? _self.sourcePresent : sourcePresent // ignore: cast_nullable_to_non_nullable
as bool,authorKind: null == authorKind ? _self.authorKind : authorKind // ignore: cast_nullable_to_non_nullable
as String,sourceSizeBytes: freezed == sourceSizeBytes ? _self.sourceSizeBytes : sourceSizeBytes // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,sourceSha256: freezed == sourceSha256 ? _self.sourceSha256 : sourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,authorId: freezed == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String?,authorName: freezed == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String?,authorClientId: freezed == authorClientId ? _self.authorClientId : authorClientId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MintAgentKeyResponse {

@JsonKey(name: 'agent_id') String get agentId;@JsonKey(name: 'key_id') String get keyId;@JsonKey(name: 'key') String get key;@JsonKey(name: 'note') String get note;
/// Create a copy of MintAgentKeyResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MintAgentKeyResponseCopyWith<MintAgentKeyResponse> get copyWith => _$MintAgentKeyResponseCopyWithImpl<MintAgentKeyResponse>(this as MintAgentKeyResponse, _$identity);

  /// Serializes this MintAgentKeyResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MintAgentKeyResponse&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.keyId, keyId) || other.keyId == keyId)&&(identical(other.key, key) || other.key == key)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,agentId,keyId,key,note);

@override
String toString() {
  return 'MintAgentKeyResponse(agentId: $agentId, keyId: $keyId, key: $key, note: $note)';
}


}

/// @nodoc
abstract mixin class $MintAgentKeyResponseCopyWith<$Res>  {
  factory $MintAgentKeyResponseCopyWith(MintAgentKeyResponse value, $Res Function(MintAgentKeyResponse) _then) = _$MintAgentKeyResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'agent_id') String agentId,@JsonKey(name: 'key_id') String keyId,@JsonKey(name: 'key') String key,@JsonKey(name: 'note') String note
});




}
/// @nodoc
class _$MintAgentKeyResponseCopyWithImpl<$Res>
    implements $MintAgentKeyResponseCopyWith<$Res> {
  _$MintAgentKeyResponseCopyWithImpl(this._self, this._then);

  final MintAgentKeyResponse _self;
  final $Res Function(MintAgentKeyResponse) _then;

/// Create a copy of MintAgentKeyResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? agentId = null,Object? keyId = null,Object? key = null,Object? note = null,}) {
  return _then(_self.copyWith(
agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,keyId: null == keyId ? _self.keyId : keyId // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MintAgentKeyResponse].
extension MintAgentKeyResponsePatterns on MintAgentKeyResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MintAgentKeyResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MintAgentKeyResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MintAgentKeyResponse value)  $default,){
final _that = this;
switch (_that) {
case _MintAgentKeyResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MintAgentKeyResponse value)?  $default,){
final _that = this;
switch (_that) {
case _MintAgentKeyResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'key_id')  String keyId, @JsonKey(name: 'key')  String key, @JsonKey(name: 'note')  String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MintAgentKeyResponse() when $default != null:
return $default(_that.agentId,_that.keyId,_that.key,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'key_id')  String keyId, @JsonKey(name: 'key')  String key, @JsonKey(name: 'note')  String note)  $default,) {final _that = this;
switch (_that) {
case _MintAgentKeyResponse():
return $default(_that.agentId,_that.keyId,_that.key,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'key_id')  String keyId, @JsonKey(name: 'key')  String key, @JsonKey(name: 'note')  String note)?  $default,) {final _that = this;
switch (_that) {
case _MintAgentKeyResponse() when $default != null:
return $default(_that.agentId,_that.keyId,_that.key,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MintAgentKeyResponse implements MintAgentKeyResponse {
  const _MintAgentKeyResponse({@JsonKey(name: 'agent_id') required this.agentId, @JsonKey(name: 'key_id') required this.keyId, @JsonKey(name: 'key') required this.key, @JsonKey(name: 'note') required this.note});
  factory _MintAgentKeyResponse.fromJson(Map<String, dynamic> json) => _$MintAgentKeyResponseFromJson(json);

@override@JsonKey(name: 'agent_id') final  String agentId;
@override@JsonKey(name: 'key_id') final  String keyId;
@override@JsonKey(name: 'key') final  String key;
@override@JsonKey(name: 'note') final  String note;

/// Create a copy of MintAgentKeyResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MintAgentKeyResponseCopyWith<_MintAgentKeyResponse> get copyWith => __$MintAgentKeyResponseCopyWithImpl<_MintAgentKeyResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MintAgentKeyResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MintAgentKeyResponse&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.keyId, keyId) || other.keyId == keyId)&&(identical(other.key, key) || other.key == key)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,agentId,keyId,key,note);

@override
String toString() {
  return 'MintAgentKeyResponse(agentId: $agentId, keyId: $keyId, key: $key, note: $note)';
}


}

/// @nodoc
abstract mixin class _$MintAgentKeyResponseCopyWith<$Res> implements $MintAgentKeyResponseCopyWith<$Res> {
  factory _$MintAgentKeyResponseCopyWith(_MintAgentKeyResponse value, $Res Function(_MintAgentKeyResponse) _then) = __$MintAgentKeyResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'agent_id') String agentId,@JsonKey(name: 'key_id') String keyId,@JsonKey(name: 'key') String key,@JsonKey(name: 'note') String note
});




}
/// @nodoc
class __$MintAgentKeyResponseCopyWithImpl<$Res>
    implements _$MintAgentKeyResponseCopyWith<$Res> {
  __$MintAgentKeyResponseCopyWithImpl(this._self, this._then);

  final _MintAgentKeyResponse _self;
  final $Res Function(_MintAgentKeyResponse) _then;

/// Create a copy of MintAgentKeyResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? agentId = null,Object? keyId = null,Object? key = null,Object? note = null,}) {
  return _then(_MintAgentKeyResponse(
agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,keyId: null == keyId ? _self.keyId : keyId // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$OrphanDocumentsResponse {

@JsonKey(name: 'documents') List<DocumentListing> get documents;
/// Create a copy of OrphanDocumentsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrphanDocumentsResponseCopyWith<OrphanDocumentsResponse> get copyWith => _$OrphanDocumentsResponseCopyWithImpl<OrphanDocumentsResponse>(this as OrphanDocumentsResponse, _$identity);

  /// Serializes this OrphanDocumentsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrphanDocumentsResponse&&const DeepCollectionEquality().equals(other.documents, documents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(documents));

@override
String toString() {
  return 'OrphanDocumentsResponse(documents: $documents)';
}


}

/// @nodoc
abstract mixin class $OrphanDocumentsResponseCopyWith<$Res>  {
  factory $OrphanDocumentsResponseCopyWith(OrphanDocumentsResponse value, $Res Function(OrphanDocumentsResponse) _then) = _$OrphanDocumentsResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'documents') List<DocumentListing> documents
});




}
/// @nodoc
class _$OrphanDocumentsResponseCopyWithImpl<$Res>
    implements $OrphanDocumentsResponseCopyWith<$Res> {
  _$OrphanDocumentsResponseCopyWithImpl(this._self, this._then);

  final OrphanDocumentsResponse _self;
  final $Res Function(OrphanDocumentsResponse) _then;

/// Create a copy of OrphanDocumentsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? documents = null,}) {
  return _then(_self.copyWith(
documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as List<DocumentListing>,
  ));
}

}


/// Adds pattern-matching-related methods to [OrphanDocumentsResponse].
extension OrphanDocumentsResponsePatterns on OrphanDocumentsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrphanDocumentsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrphanDocumentsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrphanDocumentsResponse value)  $default,){
final _that = this;
switch (_that) {
case _OrphanDocumentsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrphanDocumentsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _OrphanDocumentsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'documents')  List<DocumentListing> documents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrphanDocumentsResponse() when $default != null:
return $default(_that.documents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'documents')  List<DocumentListing> documents)  $default,) {final _that = this;
switch (_that) {
case _OrphanDocumentsResponse():
return $default(_that.documents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'documents')  List<DocumentListing> documents)?  $default,) {final _that = this;
switch (_that) {
case _OrphanDocumentsResponse() when $default != null:
return $default(_that.documents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrphanDocumentsResponse implements OrphanDocumentsResponse {
  const _OrphanDocumentsResponse({@JsonKey(name: 'documents') required final  List<DocumentListing> documents}): _documents = documents;
  factory _OrphanDocumentsResponse.fromJson(Map<String, dynamic> json) => _$OrphanDocumentsResponseFromJson(json);

 final  List<DocumentListing> _documents;
@override@JsonKey(name: 'documents') List<DocumentListing> get documents {
  if (_documents is EqualUnmodifiableListView) return _documents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documents);
}


/// Create a copy of OrphanDocumentsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrphanDocumentsResponseCopyWith<_OrphanDocumentsResponse> get copyWith => __$OrphanDocumentsResponseCopyWithImpl<_OrphanDocumentsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrphanDocumentsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrphanDocumentsResponse&&const DeepCollectionEquality().equals(other._documents, _documents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_documents));

@override
String toString() {
  return 'OrphanDocumentsResponse(documents: $documents)';
}


}

/// @nodoc
abstract mixin class _$OrphanDocumentsResponseCopyWith<$Res> implements $OrphanDocumentsResponseCopyWith<$Res> {
  factory _$OrphanDocumentsResponseCopyWith(_OrphanDocumentsResponse value, $Res Function(_OrphanDocumentsResponse) _then) = __$OrphanDocumentsResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'documents') List<DocumentListing> documents
});




}
/// @nodoc
class __$OrphanDocumentsResponseCopyWithImpl<$Res>
    implements _$OrphanDocumentsResponseCopyWith<$Res> {
  __$OrphanDocumentsResponseCopyWithImpl(this._self, this._then);

  final _OrphanDocumentsResponse _self;
  final $Res Function(_OrphanDocumentsResponse) _then;

/// Create a copy of OrphanDocumentsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? documents = null,}) {
  return _then(_OrphanDocumentsResponse(
documents: null == documents ? _self._documents : documents // ignore: cast_nullable_to_non_nullable
as List<DocumentListing>,
  ));
}


}


/// @nodoc
mixin _$PackDocument {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt;@JsonKey(name: 'created_by_kind') String get createdByKind;@JsonKey(name: 'open_notes_for_agent') int get openNotesForAgent;@JsonKey(name: 'open_notes_for_operator') int get openNotesForOperator;@JsonKey(name: 'tags') List<String> get tags;@JsonKey(name: 'status') String get status;@JsonKey(name: 'visibility') String get visibility;@JsonKey(name: 'content') String get content;@JsonKey(name: 'format') String get format;@JsonKey(name: 'converter_v') String get converterV;@JsonKey(name: 'version') int get version;@JsonKey(name: 'current_ver') int? get currentVer;@JsonKey(name: 'current_version_at') DateTime? get currentVersionAt;@JsonKey(name: 'created_by_id') String? get createdById;@JsonKey(name: 'created_by_name') String? get createdByName;@JsonKey(name: 'current_author_kind') String? get currentAuthorKind;@JsonKey(name: 'current_author_id') String? get currentAuthorId;@JsonKey(name: 'current_author_name') String? get currentAuthorName;@JsonKey(name: 'current_author_client_id') String? get currentAuthorClientId;@JsonKey(name: 'current_size') int? get currentSize;@JsonKey(name: 'current_source_sha256') String? get currentSourceSha256;@JsonKey(name: 'published_ver') int? get publishedVer;@JsonKey(name: 'published_source_sha256') String? get publishedSourceSha256;@JsonKey(name: 'current_script_profile') String? get currentScriptProfile;@JsonKey(name: 'published_script_profile') String? get publishedScriptProfile;@JsonKey(name: 'last_note_at') DateTime? get lastNoteAt;@JsonKey(name: 'revoked_at') DateTime? get revokedAt;@JsonKey(name: 'title') String? get title;@JsonKey(name: 'description') String? get description;@JsonKey(name: 'slug') String? get slug;@JsonKey(name: 'superseded_by') String? get supersededBy;@JsonKey(name: 'score') double? get score;@JsonKey(name: 'matched_field') String? get matchedField;@JsonKey(name: 'snippet') String? get snippet;@JsonKey(name: 'tier') String? get tier;@JsonKey(name: 'hint') String? get hint;
/// Create a copy of PackDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackDocumentCopyWith<PackDocument> get copyWith => _$PackDocumentCopyWithImpl<PackDocument>(this as PackDocument, _$identity);

  /// Serializes this PackDocument to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackDocument&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.createdByKind, createdByKind) || other.createdByKind == createdByKind)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&const DeepCollectionEquality().equals(other.tags, tags)&&(identical(other.status, status) || other.status == status)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.content, content) || other.content == content)&&(identical(other.format, format) || other.format == format)&&(identical(other.converterV, converterV) || other.converterV == converterV)&&(identical(other.version, version) || other.version == version)&&(identical(other.currentVer, currentVer) || other.currentVer == currentVer)&&(identical(other.currentVersionAt, currentVersionAt) || other.currentVersionAt == currentVersionAt)&&(identical(other.createdById, createdById) || other.createdById == createdById)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.currentAuthorKind, currentAuthorKind) || other.currentAuthorKind == currentAuthorKind)&&(identical(other.currentAuthorId, currentAuthorId) || other.currentAuthorId == currentAuthorId)&&(identical(other.currentAuthorName, currentAuthorName) || other.currentAuthorName == currentAuthorName)&&(identical(other.currentAuthorClientId, currentAuthorClientId) || other.currentAuthorClientId == currentAuthorClientId)&&(identical(other.currentSize, currentSize) || other.currentSize == currentSize)&&(identical(other.currentSourceSha256, currentSourceSha256) || other.currentSourceSha256 == currentSourceSha256)&&(identical(other.publishedVer, publishedVer) || other.publishedVer == publishedVer)&&(identical(other.publishedSourceSha256, publishedSourceSha256) || other.publishedSourceSha256 == publishedSourceSha256)&&(identical(other.currentScriptProfile, currentScriptProfile) || other.currentScriptProfile == currentScriptProfile)&&(identical(other.publishedScriptProfile, publishedScriptProfile) || other.publishedScriptProfile == publishedScriptProfile)&&(identical(other.lastNoteAt, lastNoteAt) || other.lastNoteAt == lastNoteAt)&&(identical(other.revokedAt, revokedAt) || other.revokedAt == revokedAt)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy)&&(identical(other.score, score) || other.score == score)&&(identical(other.matchedField, matchedField) || other.matchedField == matchedField)&&(identical(other.snippet, snippet) || other.snippet == snippet)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.hint, hint) || other.hint == hint));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,publicId,createdAt,updatedAt,createdByKind,openNotesForAgent,openNotesForOperator,const DeepCollectionEquality().hash(tags),status,visibility,content,format,converterV,version,currentVer,currentVersionAt,createdById,createdByName,currentAuthorKind,currentAuthorId,currentAuthorName,currentAuthorClientId,currentSize,currentSourceSha256,publishedVer,publishedSourceSha256,currentScriptProfile,publishedScriptProfile,lastNoteAt,revokedAt,title,description,slug,supersededBy,score,matchedField,snippet,tier,hint]);

@override
String toString() {
  return 'PackDocument(publicId: $publicId, createdAt: $createdAt, updatedAt: $updatedAt, createdByKind: $createdByKind, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, tags: $tags, status: $status, visibility: $visibility, content: $content, format: $format, converterV: $converterV, version: $version, currentVer: $currentVer, currentVersionAt: $currentVersionAt, createdById: $createdById, createdByName: $createdByName, currentAuthorKind: $currentAuthorKind, currentAuthorId: $currentAuthorId, currentAuthorName: $currentAuthorName, currentAuthorClientId: $currentAuthorClientId, currentSize: $currentSize, currentSourceSha256: $currentSourceSha256, publishedVer: $publishedVer, publishedSourceSha256: $publishedSourceSha256, currentScriptProfile: $currentScriptProfile, publishedScriptProfile: $publishedScriptProfile, lastNoteAt: $lastNoteAt, revokedAt: $revokedAt, title: $title, description: $description, slug: $slug, supersededBy: $supersededBy, score: $score, matchedField: $matchedField, snippet: $snippet, tier: $tier, hint: $hint)';
}


}

/// @nodoc
abstract mixin class $PackDocumentCopyWith<$Res>  {
  factory $PackDocumentCopyWith(PackDocument value, $Res Function(PackDocument) _then) = _$PackDocumentCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'created_by_kind') String createdByKind,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'status') String status,@JsonKey(name: 'visibility') String visibility,@JsonKey(name: 'content') String content,@JsonKey(name: 'format') String format,@JsonKey(name: 'converter_v') String converterV,@JsonKey(name: 'version') int version,@JsonKey(name: 'current_ver') int? currentVer,@JsonKey(name: 'current_version_at') DateTime? currentVersionAt,@JsonKey(name: 'created_by_id') String? createdById,@JsonKey(name: 'created_by_name') String? createdByName,@JsonKey(name: 'current_author_kind') String? currentAuthorKind,@JsonKey(name: 'current_author_id') String? currentAuthorId,@JsonKey(name: 'current_author_name') String? currentAuthorName,@JsonKey(name: 'current_author_client_id') String? currentAuthorClientId,@JsonKey(name: 'current_size') int? currentSize,@JsonKey(name: 'current_source_sha256') String? currentSourceSha256,@JsonKey(name: 'published_ver') int? publishedVer,@JsonKey(name: 'published_source_sha256') String? publishedSourceSha256,@JsonKey(name: 'current_script_profile') String? currentScriptProfile,@JsonKey(name: 'published_script_profile') String? publishedScriptProfile,@JsonKey(name: 'last_note_at') DateTime? lastNoteAt,@JsonKey(name: 'revoked_at') DateTime? revokedAt,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'superseded_by') String? supersededBy,@JsonKey(name: 'score') double? score,@JsonKey(name: 'matched_field') String? matchedField,@JsonKey(name: 'snippet') String? snippet,@JsonKey(name: 'tier') String? tier,@JsonKey(name: 'hint') String? hint
});




}
/// @nodoc
class _$PackDocumentCopyWithImpl<$Res>
    implements $PackDocumentCopyWith<$Res> {
  _$PackDocumentCopyWithImpl(this._self, this._then);

  final PackDocument _self;
  final $Res Function(PackDocument) _then;

/// Create a copy of PackDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? createdAt = null,Object? updatedAt = null,Object? createdByKind = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? tags = null,Object? status = null,Object? visibility = null,Object? content = null,Object? format = null,Object? converterV = null,Object? version = null,Object? currentVer = freezed,Object? currentVersionAt = freezed,Object? createdById = freezed,Object? createdByName = freezed,Object? currentAuthorKind = freezed,Object? currentAuthorId = freezed,Object? currentAuthorName = freezed,Object? currentAuthorClientId = freezed,Object? currentSize = freezed,Object? currentSourceSha256 = freezed,Object? publishedVer = freezed,Object? publishedSourceSha256 = freezed,Object? currentScriptProfile = freezed,Object? publishedScriptProfile = freezed,Object? lastNoteAt = freezed,Object? revokedAt = freezed,Object? title = freezed,Object? description = freezed,Object? slug = freezed,Object? supersededBy = freezed,Object? score = freezed,Object? matchedField = freezed,Object? snippet = freezed,Object? tier = freezed,Object? hint = freezed,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByKind: null == createdByKind ? _self.createdByKind : createdByKind // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,converterV: null == converterV ? _self.converterV : converterV // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,currentVer: freezed == currentVer ? _self.currentVer : currentVer // ignore: cast_nullable_to_non_nullable
as int?,currentVersionAt: freezed == currentVersionAt ? _self.currentVersionAt : currentVersionAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdById: freezed == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String?,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorKind: freezed == currentAuthorKind ? _self.currentAuthorKind : currentAuthorKind // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorId: freezed == currentAuthorId ? _self.currentAuthorId : currentAuthorId // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorName: freezed == currentAuthorName ? _self.currentAuthorName : currentAuthorName // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorClientId: freezed == currentAuthorClientId ? _self.currentAuthorClientId : currentAuthorClientId // ignore: cast_nullable_to_non_nullable
as String?,currentSize: freezed == currentSize ? _self.currentSize : currentSize // ignore: cast_nullable_to_non_nullable
as int?,currentSourceSha256: freezed == currentSourceSha256 ? _self.currentSourceSha256 : currentSourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,publishedVer: freezed == publishedVer ? _self.publishedVer : publishedVer // ignore: cast_nullable_to_non_nullable
as int?,publishedSourceSha256: freezed == publishedSourceSha256 ? _self.publishedSourceSha256 : publishedSourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,currentScriptProfile: freezed == currentScriptProfile ? _self.currentScriptProfile : currentScriptProfile // ignore: cast_nullable_to_non_nullable
as String?,publishedScriptProfile: freezed == publishedScriptProfile ? _self.publishedScriptProfile : publishedScriptProfile // ignore: cast_nullable_to_non_nullable
as String?,lastNoteAt: freezed == lastNoteAt ? _self.lastNoteAt : lastNoteAt // ignore: cast_nullable_to_non_nullable
as DateTime?,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double?,matchedField: freezed == matchedField ? _self.matchedField : matchedField // ignore: cast_nullable_to_non_nullable
as String?,snippet: freezed == snippet ? _self.snippet : snippet // ignore: cast_nullable_to_non_nullable
as String?,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as String?,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PackDocument].
extension PackDocumentPatterns on PackDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackDocument value)  $default,){
final _that = this;
switch (_that) {
case _PackDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackDocument value)?  $default,){
final _that = this;
switch (_that) {
case _PackDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'created_by_kind')  String createdByKind, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'content')  String content, @JsonKey(name: 'format')  String format, @JsonKey(name: 'converter_v')  String converterV, @JsonKey(name: 'version')  int version, @JsonKey(name: 'current_ver')  int? currentVer, @JsonKey(name: 'current_version_at')  DateTime? currentVersionAt, @JsonKey(name: 'created_by_id')  String? createdById, @JsonKey(name: 'created_by_name')  String? createdByName, @JsonKey(name: 'current_author_kind')  String? currentAuthorKind, @JsonKey(name: 'current_author_id')  String? currentAuthorId, @JsonKey(name: 'current_author_name')  String? currentAuthorName, @JsonKey(name: 'current_author_client_id')  String? currentAuthorClientId, @JsonKey(name: 'current_size')  int? currentSize, @JsonKey(name: 'current_source_sha256')  String? currentSourceSha256, @JsonKey(name: 'published_ver')  int? publishedVer, @JsonKey(name: 'published_source_sha256')  String? publishedSourceSha256, @JsonKey(name: 'current_script_profile')  String? currentScriptProfile, @JsonKey(name: 'published_script_profile')  String? publishedScriptProfile, @JsonKey(name: 'last_note_at')  DateTime? lastNoteAt, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy, @JsonKey(name: 'score')  double? score, @JsonKey(name: 'matched_field')  String? matchedField, @JsonKey(name: 'snippet')  String? snippet, @JsonKey(name: 'tier')  String? tier, @JsonKey(name: 'hint')  String? hint)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackDocument() when $default != null:
return $default(_that.publicId,_that.createdAt,_that.updatedAt,_that.createdByKind,_that.openNotesForAgent,_that.openNotesForOperator,_that.tags,_that.status,_that.visibility,_that.content,_that.format,_that.converterV,_that.version,_that.currentVer,_that.currentVersionAt,_that.createdById,_that.createdByName,_that.currentAuthorKind,_that.currentAuthorId,_that.currentAuthorName,_that.currentAuthorClientId,_that.currentSize,_that.currentSourceSha256,_that.publishedVer,_that.publishedSourceSha256,_that.currentScriptProfile,_that.publishedScriptProfile,_that.lastNoteAt,_that.revokedAt,_that.title,_that.description,_that.slug,_that.supersededBy,_that.score,_that.matchedField,_that.snippet,_that.tier,_that.hint);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'created_by_kind')  String createdByKind, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'content')  String content, @JsonKey(name: 'format')  String format, @JsonKey(name: 'converter_v')  String converterV, @JsonKey(name: 'version')  int version, @JsonKey(name: 'current_ver')  int? currentVer, @JsonKey(name: 'current_version_at')  DateTime? currentVersionAt, @JsonKey(name: 'created_by_id')  String? createdById, @JsonKey(name: 'created_by_name')  String? createdByName, @JsonKey(name: 'current_author_kind')  String? currentAuthorKind, @JsonKey(name: 'current_author_id')  String? currentAuthorId, @JsonKey(name: 'current_author_name')  String? currentAuthorName, @JsonKey(name: 'current_author_client_id')  String? currentAuthorClientId, @JsonKey(name: 'current_size')  int? currentSize, @JsonKey(name: 'current_source_sha256')  String? currentSourceSha256, @JsonKey(name: 'published_ver')  int? publishedVer, @JsonKey(name: 'published_source_sha256')  String? publishedSourceSha256, @JsonKey(name: 'current_script_profile')  String? currentScriptProfile, @JsonKey(name: 'published_script_profile')  String? publishedScriptProfile, @JsonKey(name: 'last_note_at')  DateTime? lastNoteAt, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy, @JsonKey(name: 'score')  double? score, @JsonKey(name: 'matched_field')  String? matchedField, @JsonKey(name: 'snippet')  String? snippet, @JsonKey(name: 'tier')  String? tier, @JsonKey(name: 'hint')  String? hint)  $default,) {final _that = this;
switch (_that) {
case _PackDocument():
return $default(_that.publicId,_that.createdAt,_that.updatedAt,_that.createdByKind,_that.openNotesForAgent,_that.openNotesForOperator,_that.tags,_that.status,_that.visibility,_that.content,_that.format,_that.converterV,_that.version,_that.currentVer,_that.currentVersionAt,_that.createdById,_that.createdByName,_that.currentAuthorKind,_that.currentAuthorId,_that.currentAuthorName,_that.currentAuthorClientId,_that.currentSize,_that.currentSourceSha256,_that.publishedVer,_that.publishedSourceSha256,_that.currentScriptProfile,_that.publishedScriptProfile,_that.lastNoteAt,_that.revokedAt,_that.title,_that.description,_that.slug,_that.supersededBy,_that.score,_that.matchedField,_that.snippet,_that.tier,_that.hint);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'created_by_kind')  String createdByKind, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'content')  String content, @JsonKey(name: 'format')  String format, @JsonKey(name: 'converter_v')  String converterV, @JsonKey(name: 'version')  int version, @JsonKey(name: 'current_ver')  int? currentVer, @JsonKey(name: 'current_version_at')  DateTime? currentVersionAt, @JsonKey(name: 'created_by_id')  String? createdById, @JsonKey(name: 'created_by_name')  String? createdByName, @JsonKey(name: 'current_author_kind')  String? currentAuthorKind, @JsonKey(name: 'current_author_id')  String? currentAuthorId, @JsonKey(name: 'current_author_name')  String? currentAuthorName, @JsonKey(name: 'current_author_client_id')  String? currentAuthorClientId, @JsonKey(name: 'current_size')  int? currentSize, @JsonKey(name: 'current_source_sha256')  String? currentSourceSha256, @JsonKey(name: 'published_ver')  int? publishedVer, @JsonKey(name: 'published_source_sha256')  String? publishedSourceSha256, @JsonKey(name: 'current_script_profile')  String? currentScriptProfile, @JsonKey(name: 'published_script_profile')  String? publishedScriptProfile, @JsonKey(name: 'last_note_at')  DateTime? lastNoteAt, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy, @JsonKey(name: 'score')  double? score, @JsonKey(name: 'matched_field')  String? matchedField, @JsonKey(name: 'snippet')  String? snippet, @JsonKey(name: 'tier')  String? tier, @JsonKey(name: 'hint')  String? hint)?  $default,) {final _that = this;
switch (_that) {
case _PackDocument() when $default != null:
return $default(_that.publicId,_that.createdAt,_that.updatedAt,_that.createdByKind,_that.openNotesForAgent,_that.openNotesForOperator,_that.tags,_that.status,_that.visibility,_that.content,_that.format,_that.converterV,_that.version,_that.currentVer,_that.currentVersionAt,_that.createdById,_that.createdByName,_that.currentAuthorKind,_that.currentAuthorId,_that.currentAuthorName,_that.currentAuthorClientId,_that.currentSize,_that.currentSourceSha256,_that.publishedVer,_that.publishedSourceSha256,_that.currentScriptProfile,_that.publishedScriptProfile,_that.lastNoteAt,_that.revokedAt,_that.title,_that.description,_that.slug,_that.supersededBy,_that.score,_that.matchedField,_that.snippet,_that.tier,_that.hint);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackDocument implements PackDocument {
  const _PackDocument({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, @JsonKey(name: 'created_by_kind') required this.createdByKind, @JsonKey(name: 'open_notes_for_agent') required this.openNotesForAgent, @JsonKey(name: 'open_notes_for_operator') required this.openNotesForOperator, @JsonKey(name: 'tags') required final  List<String> tags, @JsonKey(name: 'status') required this.status, @JsonKey(name: 'visibility') required this.visibility, @JsonKey(name: 'content') required this.content, @JsonKey(name: 'format') required this.format, @JsonKey(name: 'converter_v') required this.converterV, @JsonKey(name: 'version') required this.version, @JsonKey(name: 'current_ver') this.currentVer, @JsonKey(name: 'current_version_at') this.currentVersionAt, @JsonKey(name: 'created_by_id') this.createdById, @JsonKey(name: 'created_by_name') this.createdByName, @JsonKey(name: 'current_author_kind') this.currentAuthorKind, @JsonKey(name: 'current_author_id') this.currentAuthorId, @JsonKey(name: 'current_author_name') this.currentAuthorName, @JsonKey(name: 'current_author_client_id') this.currentAuthorClientId, @JsonKey(name: 'current_size') this.currentSize, @JsonKey(name: 'current_source_sha256') this.currentSourceSha256, @JsonKey(name: 'published_ver') this.publishedVer, @JsonKey(name: 'published_source_sha256') this.publishedSourceSha256, @JsonKey(name: 'current_script_profile') this.currentScriptProfile, @JsonKey(name: 'published_script_profile') this.publishedScriptProfile, @JsonKey(name: 'last_note_at') this.lastNoteAt, @JsonKey(name: 'revoked_at') this.revokedAt, @JsonKey(name: 'title') this.title, @JsonKey(name: 'description') this.description, @JsonKey(name: 'slug') this.slug, @JsonKey(name: 'superseded_by') this.supersededBy, @JsonKey(name: 'score') this.score, @JsonKey(name: 'matched_field') this.matchedField, @JsonKey(name: 'snippet') this.snippet, @JsonKey(name: 'tier') this.tier, @JsonKey(name: 'hint') this.hint}): _tags = tags;
  factory _PackDocument.fromJson(Map<String, dynamic> json) => _$PackDocumentFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
@override@JsonKey(name: 'created_by_kind') final  String createdByKind;
@override@JsonKey(name: 'open_notes_for_agent') final  int openNotesForAgent;
@override@JsonKey(name: 'open_notes_for_operator') final  int openNotesForOperator;
 final  List<String> _tags;
@override@JsonKey(name: 'tags') List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey(name: 'status') final  String status;
@override@JsonKey(name: 'visibility') final  String visibility;
@override@JsonKey(name: 'content') final  String content;
@override@JsonKey(name: 'format') final  String format;
@override@JsonKey(name: 'converter_v') final  String converterV;
@override@JsonKey(name: 'version') final  int version;
@override@JsonKey(name: 'current_ver') final  int? currentVer;
@override@JsonKey(name: 'current_version_at') final  DateTime? currentVersionAt;
@override@JsonKey(name: 'created_by_id') final  String? createdById;
@override@JsonKey(name: 'created_by_name') final  String? createdByName;
@override@JsonKey(name: 'current_author_kind') final  String? currentAuthorKind;
@override@JsonKey(name: 'current_author_id') final  String? currentAuthorId;
@override@JsonKey(name: 'current_author_name') final  String? currentAuthorName;
@override@JsonKey(name: 'current_author_client_id') final  String? currentAuthorClientId;
@override@JsonKey(name: 'current_size') final  int? currentSize;
@override@JsonKey(name: 'current_source_sha256') final  String? currentSourceSha256;
@override@JsonKey(name: 'published_ver') final  int? publishedVer;
@override@JsonKey(name: 'published_source_sha256') final  String? publishedSourceSha256;
@override@JsonKey(name: 'current_script_profile') final  String? currentScriptProfile;
@override@JsonKey(name: 'published_script_profile') final  String? publishedScriptProfile;
@override@JsonKey(name: 'last_note_at') final  DateTime? lastNoteAt;
@override@JsonKey(name: 'revoked_at') final  DateTime? revokedAt;
@override@JsonKey(name: 'title') final  String? title;
@override@JsonKey(name: 'description') final  String? description;
@override@JsonKey(name: 'slug') final  String? slug;
@override@JsonKey(name: 'superseded_by') final  String? supersededBy;
@override@JsonKey(name: 'score') final  double? score;
@override@JsonKey(name: 'matched_field') final  String? matchedField;
@override@JsonKey(name: 'snippet') final  String? snippet;
@override@JsonKey(name: 'tier') final  String? tier;
@override@JsonKey(name: 'hint') final  String? hint;

/// Create a copy of PackDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackDocumentCopyWith<_PackDocument> get copyWith => __$PackDocumentCopyWithImpl<_PackDocument>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackDocumentToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackDocument&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.createdByKind, createdByKind) || other.createdByKind == createdByKind)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&const DeepCollectionEquality().equals(other._tags, _tags)&&(identical(other.status, status) || other.status == status)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.content, content) || other.content == content)&&(identical(other.format, format) || other.format == format)&&(identical(other.converterV, converterV) || other.converterV == converterV)&&(identical(other.version, version) || other.version == version)&&(identical(other.currentVer, currentVer) || other.currentVer == currentVer)&&(identical(other.currentVersionAt, currentVersionAt) || other.currentVersionAt == currentVersionAt)&&(identical(other.createdById, createdById) || other.createdById == createdById)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.currentAuthorKind, currentAuthorKind) || other.currentAuthorKind == currentAuthorKind)&&(identical(other.currentAuthorId, currentAuthorId) || other.currentAuthorId == currentAuthorId)&&(identical(other.currentAuthorName, currentAuthorName) || other.currentAuthorName == currentAuthorName)&&(identical(other.currentAuthorClientId, currentAuthorClientId) || other.currentAuthorClientId == currentAuthorClientId)&&(identical(other.currentSize, currentSize) || other.currentSize == currentSize)&&(identical(other.currentSourceSha256, currentSourceSha256) || other.currentSourceSha256 == currentSourceSha256)&&(identical(other.publishedVer, publishedVer) || other.publishedVer == publishedVer)&&(identical(other.publishedSourceSha256, publishedSourceSha256) || other.publishedSourceSha256 == publishedSourceSha256)&&(identical(other.currentScriptProfile, currentScriptProfile) || other.currentScriptProfile == currentScriptProfile)&&(identical(other.publishedScriptProfile, publishedScriptProfile) || other.publishedScriptProfile == publishedScriptProfile)&&(identical(other.lastNoteAt, lastNoteAt) || other.lastNoteAt == lastNoteAt)&&(identical(other.revokedAt, revokedAt) || other.revokedAt == revokedAt)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy)&&(identical(other.score, score) || other.score == score)&&(identical(other.matchedField, matchedField) || other.matchedField == matchedField)&&(identical(other.snippet, snippet) || other.snippet == snippet)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.hint, hint) || other.hint == hint));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,publicId,createdAt,updatedAt,createdByKind,openNotesForAgent,openNotesForOperator,const DeepCollectionEquality().hash(_tags),status,visibility,content,format,converterV,version,currentVer,currentVersionAt,createdById,createdByName,currentAuthorKind,currentAuthorId,currentAuthorName,currentAuthorClientId,currentSize,currentSourceSha256,publishedVer,publishedSourceSha256,currentScriptProfile,publishedScriptProfile,lastNoteAt,revokedAt,title,description,slug,supersededBy,score,matchedField,snippet,tier,hint]);

@override
String toString() {
  return 'PackDocument(publicId: $publicId, createdAt: $createdAt, updatedAt: $updatedAt, createdByKind: $createdByKind, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, tags: $tags, status: $status, visibility: $visibility, content: $content, format: $format, converterV: $converterV, version: $version, currentVer: $currentVer, currentVersionAt: $currentVersionAt, createdById: $createdById, createdByName: $createdByName, currentAuthorKind: $currentAuthorKind, currentAuthorId: $currentAuthorId, currentAuthorName: $currentAuthorName, currentAuthorClientId: $currentAuthorClientId, currentSize: $currentSize, currentSourceSha256: $currentSourceSha256, publishedVer: $publishedVer, publishedSourceSha256: $publishedSourceSha256, currentScriptProfile: $currentScriptProfile, publishedScriptProfile: $publishedScriptProfile, lastNoteAt: $lastNoteAt, revokedAt: $revokedAt, title: $title, description: $description, slug: $slug, supersededBy: $supersededBy, score: $score, matchedField: $matchedField, snippet: $snippet, tier: $tier, hint: $hint)';
}


}

/// @nodoc
abstract mixin class _$PackDocumentCopyWith<$Res> implements $PackDocumentCopyWith<$Res> {
  factory _$PackDocumentCopyWith(_PackDocument value, $Res Function(_PackDocument) _then) = __$PackDocumentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'created_by_kind') String createdByKind,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'status') String status,@JsonKey(name: 'visibility') String visibility,@JsonKey(name: 'content') String content,@JsonKey(name: 'format') String format,@JsonKey(name: 'converter_v') String converterV,@JsonKey(name: 'version') int version,@JsonKey(name: 'current_ver') int? currentVer,@JsonKey(name: 'current_version_at') DateTime? currentVersionAt,@JsonKey(name: 'created_by_id') String? createdById,@JsonKey(name: 'created_by_name') String? createdByName,@JsonKey(name: 'current_author_kind') String? currentAuthorKind,@JsonKey(name: 'current_author_id') String? currentAuthorId,@JsonKey(name: 'current_author_name') String? currentAuthorName,@JsonKey(name: 'current_author_client_id') String? currentAuthorClientId,@JsonKey(name: 'current_size') int? currentSize,@JsonKey(name: 'current_source_sha256') String? currentSourceSha256,@JsonKey(name: 'published_ver') int? publishedVer,@JsonKey(name: 'published_source_sha256') String? publishedSourceSha256,@JsonKey(name: 'current_script_profile') String? currentScriptProfile,@JsonKey(name: 'published_script_profile') String? publishedScriptProfile,@JsonKey(name: 'last_note_at') DateTime? lastNoteAt,@JsonKey(name: 'revoked_at') DateTime? revokedAt,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'superseded_by') String? supersededBy,@JsonKey(name: 'score') double? score,@JsonKey(name: 'matched_field') String? matchedField,@JsonKey(name: 'snippet') String? snippet,@JsonKey(name: 'tier') String? tier,@JsonKey(name: 'hint') String? hint
});




}
/// @nodoc
class __$PackDocumentCopyWithImpl<$Res>
    implements _$PackDocumentCopyWith<$Res> {
  __$PackDocumentCopyWithImpl(this._self, this._then);

  final _PackDocument _self;
  final $Res Function(_PackDocument) _then;

/// Create a copy of PackDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? createdAt = null,Object? updatedAt = null,Object? createdByKind = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? tags = null,Object? status = null,Object? visibility = null,Object? content = null,Object? format = null,Object? converterV = null,Object? version = null,Object? currentVer = freezed,Object? currentVersionAt = freezed,Object? createdById = freezed,Object? createdByName = freezed,Object? currentAuthorKind = freezed,Object? currentAuthorId = freezed,Object? currentAuthorName = freezed,Object? currentAuthorClientId = freezed,Object? currentSize = freezed,Object? currentSourceSha256 = freezed,Object? publishedVer = freezed,Object? publishedSourceSha256 = freezed,Object? currentScriptProfile = freezed,Object? publishedScriptProfile = freezed,Object? lastNoteAt = freezed,Object? revokedAt = freezed,Object? title = freezed,Object? description = freezed,Object? slug = freezed,Object? supersededBy = freezed,Object? score = freezed,Object? matchedField = freezed,Object? snippet = freezed,Object? tier = freezed,Object? hint = freezed,}) {
  return _then(_PackDocument(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByKind: null == createdByKind ? _self.createdByKind : createdByKind // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,converterV: null == converterV ? _self.converterV : converterV // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,currentVer: freezed == currentVer ? _self.currentVer : currentVer // ignore: cast_nullable_to_non_nullable
as int?,currentVersionAt: freezed == currentVersionAt ? _self.currentVersionAt : currentVersionAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdById: freezed == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String?,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorKind: freezed == currentAuthorKind ? _self.currentAuthorKind : currentAuthorKind // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorId: freezed == currentAuthorId ? _self.currentAuthorId : currentAuthorId // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorName: freezed == currentAuthorName ? _self.currentAuthorName : currentAuthorName // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorClientId: freezed == currentAuthorClientId ? _self.currentAuthorClientId : currentAuthorClientId // ignore: cast_nullable_to_non_nullable
as String?,currentSize: freezed == currentSize ? _self.currentSize : currentSize // ignore: cast_nullable_to_non_nullable
as int?,currentSourceSha256: freezed == currentSourceSha256 ? _self.currentSourceSha256 : currentSourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,publishedVer: freezed == publishedVer ? _self.publishedVer : publishedVer // ignore: cast_nullable_to_non_nullable
as int?,publishedSourceSha256: freezed == publishedSourceSha256 ? _self.publishedSourceSha256 : publishedSourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,currentScriptProfile: freezed == currentScriptProfile ? _self.currentScriptProfile : currentScriptProfile // ignore: cast_nullable_to_non_nullable
as String?,publishedScriptProfile: freezed == publishedScriptProfile ? _self.publishedScriptProfile : publishedScriptProfile // ignore: cast_nullable_to_non_nullable
as String?,lastNoteAt: freezed == lastNoteAt ? _self.lastNoteAt : lastNoteAt // ignore: cast_nullable_to_non_nullable
as DateTime?,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double?,matchedField: freezed == matchedField ? _self.matchedField : matchedField // ignore: cast_nullable_to_non_nullable
as String?,snippet: freezed == snippet ? _self.snippet : snippet // ignore: cast_nullable_to_non_nullable
as String?,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as String?,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PackInfo {

@JsonKey(name: 'source') String get source;@JsonKey(name: 'budget_bytes') int get budgetBytes;@JsonKey(name: 'max_documents') int get maxDocuments;@JsonKey(name: 'used_bytes') int get usedBytes;@JsonKey(name: 'query') String? get query;@JsonKey(name: 'root') PackRoot? get root;
/// Create a copy of PackInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackInfoCopyWith<PackInfo> get copyWith => _$PackInfoCopyWithImpl<PackInfo>(this as PackInfo, _$identity);

  /// Serializes this PackInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackInfo&&(identical(other.source, source) || other.source == source)&&(identical(other.budgetBytes, budgetBytes) || other.budgetBytes == budgetBytes)&&(identical(other.maxDocuments, maxDocuments) || other.maxDocuments == maxDocuments)&&(identical(other.usedBytes, usedBytes) || other.usedBytes == usedBytes)&&(identical(other.query, query) || other.query == query)&&(identical(other.root, root) || other.root == root));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,source,budgetBytes,maxDocuments,usedBytes,query,root);

@override
String toString() {
  return 'PackInfo(source: $source, budgetBytes: $budgetBytes, maxDocuments: $maxDocuments, usedBytes: $usedBytes, query: $query, root: $root)';
}


}

/// @nodoc
abstract mixin class $PackInfoCopyWith<$Res>  {
  factory $PackInfoCopyWith(PackInfo value, $Res Function(PackInfo) _then) = _$PackInfoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'source') String source,@JsonKey(name: 'budget_bytes') int budgetBytes,@JsonKey(name: 'max_documents') int maxDocuments,@JsonKey(name: 'used_bytes') int usedBytes,@JsonKey(name: 'query') String? query,@JsonKey(name: 'root') PackRoot? root
});


$PackRootCopyWith<$Res>? get root;

}
/// @nodoc
class _$PackInfoCopyWithImpl<$Res>
    implements $PackInfoCopyWith<$Res> {
  _$PackInfoCopyWithImpl(this._self, this._then);

  final PackInfo _self;
  final $Res Function(PackInfo) _then;

/// Create a copy of PackInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? source = null,Object? budgetBytes = null,Object? maxDocuments = null,Object? usedBytes = null,Object? query = freezed,Object? root = freezed,}) {
  return _then(_self.copyWith(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,budgetBytes: null == budgetBytes ? _self.budgetBytes : budgetBytes // ignore: cast_nullable_to_non_nullable
as int,maxDocuments: null == maxDocuments ? _self.maxDocuments : maxDocuments // ignore: cast_nullable_to_non_nullable
as int,usedBytes: null == usedBytes ? _self.usedBytes : usedBytes // ignore: cast_nullable_to_non_nullable
as int,query: freezed == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String?,root: freezed == root ? _self.root : root // ignore: cast_nullable_to_non_nullable
as PackRoot?,
  ));
}
/// Create a copy of PackInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PackRootCopyWith<$Res>? get root {
    if (_self.root == null) {
    return null;
  }

  return $PackRootCopyWith<$Res>(_self.root!, (value) {
    return _then(_self.copyWith(root: value));
  });
}
}


/// Adds pattern-matching-related methods to [PackInfo].
extension PackInfoPatterns on PackInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackInfo value)  $default,){
final _that = this;
switch (_that) {
case _PackInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackInfo value)?  $default,){
final _that = this;
switch (_that) {
case _PackInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'source')  String source, @JsonKey(name: 'budget_bytes')  int budgetBytes, @JsonKey(name: 'max_documents')  int maxDocuments, @JsonKey(name: 'used_bytes')  int usedBytes, @JsonKey(name: 'query')  String? query, @JsonKey(name: 'root')  PackRoot? root)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackInfo() when $default != null:
return $default(_that.source,_that.budgetBytes,_that.maxDocuments,_that.usedBytes,_that.query,_that.root);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'source')  String source, @JsonKey(name: 'budget_bytes')  int budgetBytes, @JsonKey(name: 'max_documents')  int maxDocuments, @JsonKey(name: 'used_bytes')  int usedBytes, @JsonKey(name: 'query')  String? query, @JsonKey(name: 'root')  PackRoot? root)  $default,) {final _that = this;
switch (_that) {
case _PackInfo():
return $default(_that.source,_that.budgetBytes,_that.maxDocuments,_that.usedBytes,_that.query,_that.root);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'source')  String source, @JsonKey(name: 'budget_bytes')  int budgetBytes, @JsonKey(name: 'max_documents')  int maxDocuments, @JsonKey(name: 'used_bytes')  int usedBytes, @JsonKey(name: 'query')  String? query, @JsonKey(name: 'root')  PackRoot? root)?  $default,) {final _that = this;
switch (_that) {
case _PackInfo() when $default != null:
return $default(_that.source,_that.budgetBytes,_that.maxDocuments,_that.usedBytes,_that.query,_that.root);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackInfo implements PackInfo {
  const _PackInfo({@JsonKey(name: 'source') required this.source, @JsonKey(name: 'budget_bytes') required this.budgetBytes, @JsonKey(name: 'max_documents') required this.maxDocuments, @JsonKey(name: 'used_bytes') required this.usedBytes, @JsonKey(name: 'query') this.query, @JsonKey(name: 'root') this.root});
  factory _PackInfo.fromJson(Map<String, dynamic> json) => _$PackInfoFromJson(json);

@override@JsonKey(name: 'source') final  String source;
@override@JsonKey(name: 'budget_bytes') final  int budgetBytes;
@override@JsonKey(name: 'max_documents') final  int maxDocuments;
@override@JsonKey(name: 'used_bytes') final  int usedBytes;
@override@JsonKey(name: 'query') final  String? query;
@override@JsonKey(name: 'root') final  PackRoot? root;

/// Create a copy of PackInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackInfoCopyWith<_PackInfo> get copyWith => __$PackInfoCopyWithImpl<_PackInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackInfoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackInfo&&(identical(other.source, source) || other.source == source)&&(identical(other.budgetBytes, budgetBytes) || other.budgetBytes == budgetBytes)&&(identical(other.maxDocuments, maxDocuments) || other.maxDocuments == maxDocuments)&&(identical(other.usedBytes, usedBytes) || other.usedBytes == usedBytes)&&(identical(other.query, query) || other.query == query)&&(identical(other.root, root) || other.root == root));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,source,budgetBytes,maxDocuments,usedBytes,query,root);

@override
String toString() {
  return 'PackInfo(source: $source, budgetBytes: $budgetBytes, maxDocuments: $maxDocuments, usedBytes: $usedBytes, query: $query, root: $root)';
}


}

/// @nodoc
abstract mixin class _$PackInfoCopyWith<$Res> implements $PackInfoCopyWith<$Res> {
  factory _$PackInfoCopyWith(_PackInfo value, $Res Function(_PackInfo) _then) = __$PackInfoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'source') String source,@JsonKey(name: 'budget_bytes') int budgetBytes,@JsonKey(name: 'max_documents') int maxDocuments,@JsonKey(name: 'used_bytes') int usedBytes,@JsonKey(name: 'query') String? query,@JsonKey(name: 'root') PackRoot? root
});


@override $PackRootCopyWith<$Res>? get root;

}
/// @nodoc
class __$PackInfoCopyWithImpl<$Res>
    implements _$PackInfoCopyWith<$Res> {
  __$PackInfoCopyWithImpl(this._self, this._then);

  final _PackInfo _self;
  final $Res Function(_PackInfo) _then;

/// Create a copy of PackInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = null,Object? budgetBytes = null,Object? maxDocuments = null,Object? usedBytes = null,Object? query = freezed,Object? root = freezed,}) {
  return _then(_PackInfo(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,budgetBytes: null == budgetBytes ? _self.budgetBytes : budgetBytes // ignore: cast_nullable_to_non_nullable
as int,maxDocuments: null == maxDocuments ? _self.maxDocuments : maxDocuments // ignore: cast_nullable_to_non_nullable
as int,usedBytes: null == usedBytes ? _self.usedBytes : usedBytes // ignore: cast_nullable_to_non_nullable
as int,query: freezed == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String?,root: freezed == root ? _self.root : root // ignore: cast_nullable_to_non_nullable
as PackRoot?,
  ));
}

/// Create a copy of PackInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PackRootCopyWith<$Res>? get root {
    if (_self.root == null) {
    return null;
  }

  return $PackRootCopyWith<$Res>(_self.root!, (value) {
    return _then(_self.copyWith(root: value));
  });
}
}


/// @nodoc
mixin _$PackRoot {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'content') String get content;@JsonKey(name: 'format') String get format;@JsonKey(name: 'slug') String? get slug;@JsonKey(name: 'title') String? get title;
/// Create a copy of PackRoot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackRootCopyWith<PackRoot> get copyWith => _$PackRootCopyWithImpl<PackRoot>(this as PackRoot, _$identity);

  /// Serializes this PackRoot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackRoot&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.content, content) || other.content == content)&&(identical(other.format, format) || other.format == format)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,content,format,slug,title);

@override
String toString() {
  return 'PackRoot(publicId: $publicId, content: $content, format: $format, slug: $slug, title: $title)';
}


}

/// @nodoc
abstract mixin class $PackRootCopyWith<$Res>  {
  factory $PackRootCopyWith(PackRoot value, $Res Function(PackRoot) _then) = _$PackRootCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'content') String content,@JsonKey(name: 'format') String format,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'title') String? title
});




}
/// @nodoc
class _$PackRootCopyWithImpl<$Res>
    implements $PackRootCopyWith<$Res> {
  _$PackRootCopyWithImpl(this._self, this._then);

  final PackRoot _self;
  final $Res Function(PackRoot) _then;

/// Create a copy of PackRoot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? content = null,Object? format = null,Object? slug = freezed,Object? title = freezed,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PackRoot].
extension PackRootPatterns on PackRoot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackRoot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackRoot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackRoot value)  $default,){
final _that = this;
switch (_that) {
case _PackRoot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackRoot value)?  $default,){
final _that = this;
switch (_that) {
case _PackRoot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'content')  String content, @JsonKey(name: 'format')  String format, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'title')  String? title)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackRoot() when $default != null:
return $default(_that.publicId,_that.content,_that.format,_that.slug,_that.title);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'content')  String content, @JsonKey(name: 'format')  String format, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'title')  String? title)  $default,) {final _that = this;
switch (_that) {
case _PackRoot():
return $default(_that.publicId,_that.content,_that.format,_that.slug,_that.title);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'content')  String content, @JsonKey(name: 'format')  String format, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'title')  String? title)?  $default,) {final _that = this;
switch (_that) {
case _PackRoot() when $default != null:
return $default(_that.publicId,_that.content,_that.format,_that.slug,_that.title);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackRoot implements PackRoot {
  const _PackRoot({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'content') required this.content, @JsonKey(name: 'format') required this.format, @JsonKey(name: 'slug') this.slug, @JsonKey(name: 'title') this.title});
  factory _PackRoot.fromJson(Map<String, dynamic> json) => _$PackRootFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'content') final  String content;
@override@JsonKey(name: 'format') final  String format;
@override@JsonKey(name: 'slug') final  String? slug;
@override@JsonKey(name: 'title') final  String? title;

/// Create a copy of PackRoot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackRootCopyWith<_PackRoot> get copyWith => __$PackRootCopyWithImpl<_PackRoot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackRootToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackRoot&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.content, content) || other.content == content)&&(identical(other.format, format) || other.format == format)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,content,format,slug,title);

@override
String toString() {
  return 'PackRoot(publicId: $publicId, content: $content, format: $format, slug: $slug, title: $title)';
}


}

/// @nodoc
abstract mixin class _$PackRootCopyWith<$Res> implements $PackRootCopyWith<$Res> {
  factory _$PackRootCopyWith(_PackRoot value, $Res Function(_PackRoot) _then) = __$PackRootCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'content') String content,@JsonKey(name: 'format') String format,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'title') String? title
});




}
/// @nodoc
class __$PackRootCopyWithImpl<$Res>
    implements _$PackRootCopyWith<$Res> {
  __$PackRootCopyWithImpl(this._self, this._then);

  final _PackRoot _self;
  final $Res Function(_PackRoot) _then;

/// Create a copy of PackRoot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? content = null,Object? format = null,Object? slug = freezed,Object? title = freezed,}) {
  return _then(_PackRoot(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PackOmitted {

@JsonKey(name: 'ref') String get ref;@JsonKey(name: 'reason') String get reason;@JsonKey(name: 'public_id') String? get publicId;@JsonKey(name: 'title') String? get title;@JsonKey(name: 'size_bytes') int? get sizeBytes;@JsonKey(name: 'superseded_by') String? get supersededBy;@JsonKey(name: 'hint') String? get hint;
/// Create a copy of PackOmitted
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackOmittedCopyWith<PackOmitted> get copyWith => _$PackOmittedCopyWithImpl<PackOmitted>(this as PackOmitted, _$identity);

  /// Serializes this PackOmitted to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackOmitted&&(identical(other.ref, ref) || other.ref == ref)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.title, title) || other.title == title)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy)&&(identical(other.hint, hint) || other.hint == hint));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ref,reason,publicId,title,sizeBytes,supersededBy,hint);

@override
String toString() {
  return 'PackOmitted(ref: $ref, reason: $reason, publicId: $publicId, title: $title, sizeBytes: $sizeBytes, supersededBy: $supersededBy, hint: $hint)';
}


}

/// @nodoc
abstract mixin class $PackOmittedCopyWith<$Res>  {
  factory $PackOmittedCopyWith(PackOmitted value, $Res Function(PackOmitted) _then) = _$PackOmittedCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'ref') String ref,@JsonKey(name: 'reason') String reason,@JsonKey(name: 'public_id') String? publicId,@JsonKey(name: 'title') String? title,@JsonKey(name: 'size_bytes') int? sizeBytes,@JsonKey(name: 'superseded_by') String? supersededBy,@JsonKey(name: 'hint') String? hint
});




}
/// @nodoc
class _$PackOmittedCopyWithImpl<$Res>
    implements $PackOmittedCopyWith<$Res> {
  _$PackOmittedCopyWithImpl(this._self, this._then);

  final PackOmitted _self;
  final $Res Function(PackOmitted) _then;

/// Create a copy of PackOmitted
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ref = null,Object? reason = null,Object? publicId = freezed,Object? title = freezed,Object? sizeBytes = freezed,Object? supersededBy = freezed,Object? hint = freezed,}) {
  return _then(_self.copyWith(
ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,publicId: freezed == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PackOmitted].
extension PackOmittedPatterns on PackOmitted {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackOmitted value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackOmitted() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackOmitted value)  $default,){
final _that = this;
switch (_that) {
case _PackOmitted():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackOmitted value)?  $default,){
final _that = this;
switch (_that) {
case _PackOmitted() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'ref')  String ref, @JsonKey(name: 'reason')  String reason, @JsonKey(name: 'public_id')  String? publicId, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'size_bytes')  int? sizeBytes, @JsonKey(name: 'superseded_by')  String? supersededBy, @JsonKey(name: 'hint')  String? hint)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackOmitted() when $default != null:
return $default(_that.ref,_that.reason,_that.publicId,_that.title,_that.sizeBytes,_that.supersededBy,_that.hint);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'ref')  String ref, @JsonKey(name: 'reason')  String reason, @JsonKey(name: 'public_id')  String? publicId, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'size_bytes')  int? sizeBytes, @JsonKey(name: 'superseded_by')  String? supersededBy, @JsonKey(name: 'hint')  String? hint)  $default,) {final _that = this;
switch (_that) {
case _PackOmitted():
return $default(_that.ref,_that.reason,_that.publicId,_that.title,_that.sizeBytes,_that.supersededBy,_that.hint);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'ref')  String ref, @JsonKey(name: 'reason')  String reason, @JsonKey(name: 'public_id')  String? publicId, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'size_bytes')  int? sizeBytes, @JsonKey(name: 'superseded_by')  String? supersededBy, @JsonKey(name: 'hint')  String? hint)?  $default,) {final _that = this;
switch (_that) {
case _PackOmitted() when $default != null:
return $default(_that.ref,_that.reason,_that.publicId,_that.title,_that.sizeBytes,_that.supersededBy,_that.hint);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackOmitted implements PackOmitted {
  const _PackOmitted({@JsonKey(name: 'ref') required this.ref, @JsonKey(name: 'reason') required this.reason, @JsonKey(name: 'public_id') this.publicId, @JsonKey(name: 'title') this.title, @JsonKey(name: 'size_bytes') this.sizeBytes, @JsonKey(name: 'superseded_by') this.supersededBy, @JsonKey(name: 'hint') this.hint});
  factory _PackOmitted.fromJson(Map<String, dynamic> json) => _$PackOmittedFromJson(json);

@override@JsonKey(name: 'ref') final  String ref;
@override@JsonKey(name: 'reason') final  String reason;
@override@JsonKey(name: 'public_id') final  String? publicId;
@override@JsonKey(name: 'title') final  String? title;
@override@JsonKey(name: 'size_bytes') final  int? sizeBytes;
@override@JsonKey(name: 'superseded_by') final  String? supersededBy;
@override@JsonKey(name: 'hint') final  String? hint;

/// Create a copy of PackOmitted
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackOmittedCopyWith<_PackOmitted> get copyWith => __$PackOmittedCopyWithImpl<_PackOmitted>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackOmittedToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackOmitted&&(identical(other.ref, ref) || other.ref == ref)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.title, title) || other.title == title)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy)&&(identical(other.hint, hint) || other.hint == hint));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ref,reason,publicId,title,sizeBytes,supersededBy,hint);

@override
String toString() {
  return 'PackOmitted(ref: $ref, reason: $reason, publicId: $publicId, title: $title, sizeBytes: $sizeBytes, supersededBy: $supersededBy, hint: $hint)';
}


}

/// @nodoc
abstract mixin class _$PackOmittedCopyWith<$Res> implements $PackOmittedCopyWith<$Res> {
  factory _$PackOmittedCopyWith(_PackOmitted value, $Res Function(_PackOmitted) _then) = __$PackOmittedCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'ref') String ref,@JsonKey(name: 'reason') String reason,@JsonKey(name: 'public_id') String? publicId,@JsonKey(name: 'title') String? title,@JsonKey(name: 'size_bytes') int? sizeBytes,@JsonKey(name: 'superseded_by') String? supersededBy,@JsonKey(name: 'hint') String? hint
});




}
/// @nodoc
class __$PackOmittedCopyWithImpl<$Res>
    implements _$PackOmittedCopyWith<$Res> {
  __$PackOmittedCopyWithImpl(this._self, this._then);

  final _PackOmitted _self;
  final $Res Function(_PackOmitted) _then;

/// Create a copy of PackOmitted
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ref = null,Object? reason = null,Object? publicId = freezed,Object? title = freezed,Object? sizeBytes = freezed,Object? supersededBy = freezed,Object? hint = freezed,}) {
  return _then(_PackOmitted(
ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,publicId: freezed == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PackResponse {

@JsonKey(name: 'pack') PackInfo get pack;@JsonKey(name: 'documents') List<PackDocument> get documents;@JsonKey(name: 'omitted') List<PackOmitted> get omitted;
/// Create a copy of PackResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackResponseCopyWith<PackResponse> get copyWith => _$PackResponseCopyWithImpl<PackResponse>(this as PackResponse, _$identity);

  /// Serializes this PackResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackResponse&&(identical(other.pack, pack) || other.pack == pack)&&const DeepCollectionEquality().equals(other.documents, documents)&&const DeepCollectionEquality().equals(other.omitted, omitted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pack,const DeepCollectionEquality().hash(documents),const DeepCollectionEquality().hash(omitted));

@override
String toString() {
  return 'PackResponse(pack: $pack, documents: $documents, omitted: $omitted)';
}


}

/// @nodoc
abstract mixin class $PackResponseCopyWith<$Res>  {
  factory $PackResponseCopyWith(PackResponse value, $Res Function(PackResponse) _then) = _$PackResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'pack') PackInfo pack,@JsonKey(name: 'documents') List<PackDocument> documents,@JsonKey(name: 'omitted') List<PackOmitted> omitted
});


$PackInfoCopyWith<$Res> get pack;

}
/// @nodoc
class _$PackResponseCopyWithImpl<$Res>
    implements $PackResponseCopyWith<$Res> {
  _$PackResponseCopyWithImpl(this._self, this._then);

  final PackResponse _self;
  final $Res Function(PackResponse) _then;

/// Create a copy of PackResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pack = null,Object? documents = null,Object? omitted = null,}) {
  return _then(_self.copyWith(
pack: null == pack ? _self.pack : pack // ignore: cast_nullable_to_non_nullable
as PackInfo,documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as List<PackDocument>,omitted: null == omitted ? _self.omitted : omitted // ignore: cast_nullable_to_non_nullable
as List<PackOmitted>,
  ));
}
/// Create a copy of PackResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PackInfoCopyWith<$Res> get pack {
  
  return $PackInfoCopyWith<$Res>(_self.pack, (value) {
    return _then(_self.copyWith(pack: value));
  });
}
}


/// Adds pattern-matching-related methods to [PackResponse].
extension PackResponsePatterns on PackResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackResponse value)  $default,){
final _that = this;
switch (_that) {
case _PackResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PackResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'pack')  PackInfo pack, @JsonKey(name: 'documents')  List<PackDocument> documents, @JsonKey(name: 'omitted')  List<PackOmitted> omitted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackResponse() when $default != null:
return $default(_that.pack,_that.documents,_that.omitted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'pack')  PackInfo pack, @JsonKey(name: 'documents')  List<PackDocument> documents, @JsonKey(name: 'omitted')  List<PackOmitted> omitted)  $default,) {final _that = this;
switch (_that) {
case _PackResponse():
return $default(_that.pack,_that.documents,_that.omitted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'pack')  PackInfo pack, @JsonKey(name: 'documents')  List<PackDocument> documents, @JsonKey(name: 'omitted')  List<PackOmitted> omitted)?  $default,) {final _that = this;
switch (_that) {
case _PackResponse() when $default != null:
return $default(_that.pack,_that.documents,_that.omitted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackResponse implements PackResponse {
  const _PackResponse({@JsonKey(name: 'pack') required this.pack, @JsonKey(name: 'documents') required final  List<PackDocument> documents, @JsonKey(name: 'omitted') required final  List<PackOmitted> omitted}): _documents = documents,_omitted = omitted;
  factory _PackResponse.fromJson(Map<String, dynamic> json) => _$PackResponseFromJson(json);

@override@JsonKey(name: 'pack') final  PackInfo pack;
 final  List<PackDocument> _documents;
@override@JsonKey(name: 'documents') List<PackDocument> get documents {
  if (_documents is EqualUnmodifiableListView) return _documents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documents);
}

 final  List<PackOmitted> _omitted;
@override@JsonKey(name: 'omitted') List<PackOmitted> get omitted {
  if (_omitted is EqualUnmodifiableListView) return _omitted;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_omitted);
}


/// Create a copy of PackResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackResponseCopyWith<_PackResponse> get copyWith => __$PackResponseCopyWithImpl<_PackResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackResponse&&(identical(other.pack, pack) || other.pack == pack)&&const DeepCollectionEquality().equals(other._documents, _documents)&&const DeepCollectionEquality().equals(other._omitted, _omitted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pack,const DeepCollectionEquality().hash(_documents),const DeepCollectionEquality().hash(_omitted));

@override
String toString() {
  return 'PackResponse(pack: $pack, documents: $documents, omitted: $omitted)';
}


}

/// @nodoc
abstract mixin class _$PackResponseCopyWith<$Res> implements $PackResponseCopyWith<$Res> {
  factory _$PackResponseCopyWith(_PackResponse value, $Res Function(_PackResponse) _then) = __$PackResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'pack') PackInfo pack,@JsonKey(name: 'documents') List<PackDocument> documents,@JsonKey(name: 'omitted') List<PackOmitted> omitted
});


@override $PackInfoCopyWith<$Res> get pack;

}
/// @nodoc
class __$PackResponseCopyWithImpl<$Res>
    implements _$PackResponseCopyWith<$Res> {
  __$PackResponseCopyWithImpl(this._self, this._then);

  final _PackResponse _self;
  final $Res Function(_PackResponse) _then;

/// Create a copy of PackResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pack = null,Object? documents = null,Object? omitted = null,}) {
  return _then(_PackResponse(
pack: null == pack ? _self.pack : pack // ignore: cast_nullable_to_non_nullable
as PackInfo,documents: null == documents ? _self._documents : documents // ignore: cast_nullable_to_non_nullable
as List<PackDocument>,omitted: null == omitted ? _self._omitted : omitted // ignore: cast_nullable_to_non_nullable
as List<PackOmitted>,
  ));
}

/// Create a copy of PackResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PackInfoCopyWith<$Res> get pack {
  
  return $PackInfoCopyWith<$Res>(_self.pack, (value) {
    return _then(_self.copyWith(pack: value));
  });
}
}


/// @nodoc
mixin _$PromoteResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'published_ver') int get publishedVer;
/// Create a copy of PromoteResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PromoteResponseCopyWith<PromoteResponse> get copyWith => _$PromoteResponseCopyWithImpl<PromoteResponse>(this as PromoteResponse, _$identity);

  /// Serializes this PromoteResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PromoteResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.publishedVer, publishedVer) || other.publishedVer == publishedVer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,publishedVer);

@override
String toString() {
  return 'PromoteResponse(publicId: $publicId, publishedVer: $publishedVer)';
}


}

/// @nodoc
abstract mixin class $PromoteResponseCopyWith<$Res>  {
  factory $PromoteResponseCopyWith(PromoteResponse value, $Res Function(PromoteResponse) _then) = _$PromoteResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'published_ver') int publishedVer
});




}
/// @nodoc
class _$PromoteResponseCopyWithImpl<$Res>
    implements $PromoteResponseCopyWith<$Res> {
  _$PromoteResponseCopyWithImpl(this._self, this._then);

  final PromoteResponse _self;
  final $Res Function(PromoteResponse) _then;

/// Create a copy of PromoteResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? publishedVer = null,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,publishedVer: null == publishedVer ? _self.publishedVer : publishedVer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PromoteResponse].
extension PromoteResponsePatterns on PromoteResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PromoteResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PromoteResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PromoteResponse value)  $default,){
final _that = this;
switch (_that) {
case _PromoteResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PromoteResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PromoteResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'published_ver')  int publishedVer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PromoteResponse() when $default != null:
return $default(_that.publicId,_that.publishedVer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'published_ver')  int publishedVer)  $default,) {final _that = this;
switch (_that) {
case _PromoteResponse():
return $default(_that.publicId,_that.publishedVer);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'published_ver')  int publishedVer)?  $default,) {final _that = this;
switch (_that) {
case _PromoteResponse() when $default != null:
return $default(_that.publicId,_that.publishedVer);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PromoteResponse implements PromoteResponse {
  const _PromoteResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'published_ver') required this.publishedVer});
  factory _PromoteResponse.fromJson(Map<String, dynamic> json) => _$PromoteResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'published_ver') final  int publishedVer;

/// Create a copy of PromoteResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PromoteResponseCopyWith<_PromoteResponse> get copyWith => __$PromoteResponseCopyWithImpl<_PromoteResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PromoteResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PromoteResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.publishedVer, publishedVer) || other.publishedVer == publishedVer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,publishedVer);

@override
String toString() {
  return 'PromoteResponse(publicId: $publicId, publishedVer: $publishedVer)';
}


}

/// @nodoc
abstract mixin class _$PromoteResponseCopyWith<$Res> implements $PromoteResponseCopyWith<$Res> {
  factory _$PromoteResponseCopyWith(_PromoteResponse value, $Res Function(_PromoteResponse) _then) = __$PromoteResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'published_ver') int publishedVer
});




}
/// @nodoc
class __$PromoteResponseCopyWithImpl<$Res>
    implements _$PromoteResponseCopyWith<$Res> {
  __$PromoteResponseCopyWithImpl(this._self, this._then);

  final _PromoteResponse _self;
  final $Res Function(_PromoteResponse) _then;

/// Create a copy of PromoteResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? publishedVer = null,}) {
  return _then(_PromoteResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,publishedVer: null == publishedVer ? _self.publishedVer : publishedVer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PruneKeysResponse {

@JsonKey(name: 'mode') String get mode;@JsonKey(name: 'dry_run') bool get dryRun;@JsonKey(name: 'matched') int get matched;@JsonKey(name: 'deleted') int get deleted;
/// Create a copy of PruneKeysResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PruneKeysResponseCopyWith<PruneKeysResponse> get copyWith => _$PruneKeysResponseCopyWithImpl<PruneKeysResponse>(this as PruneKeysResponse, _$identity);

  /// Serializes this PruneKeysResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PruneKeysResponse&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.dryRun, dryRun) || other.dryRun == dryRun)&&(identical(other.matched, matched) || other.matched == matched)&&(identical(other.deleted, deleted) || other.deleted == deleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,dryRun,matched,deleted);

@override
String toString() {
  return 'PruneKeysResponse(mode: $mode, dryRun: $dryRun, matched: $matched, deleted: $deleted)';
}


}

/// @nodoc
abstract mixin class $PruneKeysResponseCopyWith<$Res>  {
  factory $PruneKeysResponseCopyWith(PruneKeysResponse value, $Res Function(PruneKeysResponse) _then) = _$PruneKeysResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'mode') String mode,@JsonKey(name: 'dry_run') bool dryRun,@JsonKey(name: 'matched') int matched,@JsonKey(name: 'deleted') int deleted
});




}
/// @nodoc
class _$PruneKeysResponseCopyWithImpl<$Res>
    implements $PruneKeysResponseCopyWith<$Res> {
  _$PruneKeysResponseCopyWithImpl(this._self, this._then);

  final PruneKeysResponse _self;
  final $Res Function(PruneKeysResponse) _then;

/// Create a copy of PruneKeysResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? dryRun = null,Object? matched = null,Object? deleted = null,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,dryRun: null == dryRun ? _self.dryRun : dryRun // ignore: cast_nullable_to_non_nullable
as bool,matched: null == matched ? _self.matched : matched // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PruneKeysResponse].
extension PruneKeysResponsePatterns on PruneKeysResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PruneKeysResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PruneKeysResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PruneKeysResponse value)  $default,){
final _that = this;
switch (_that) {
case _PruneKeysResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PruneKeysResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PruneKeysResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'dry_run')  bool dryRun, @JsonKey(name: 'matched')  int matched, @JsonKey(name: 'deleted')  int deleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PruneKeysResponse() when $default != null:
return $default(_that.mode,_that.dryRun,_that.matched,_that.deleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'dry_run')  bool dryRun, @JsonKey(name: 'matched')  int matched, @JsonKey(name: 'deleted')  int deleted)  $default,) {final _that = this;
switch (_that) {
case _PruneKeysResponse():
return $default(_that.mode,_that.dryRun,_that.matched,_that.deleted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'dry_run')  bool dryRun, @JsonKey(name: 'matched')  int matched, @JsonKey(name: 'deleted')  int deleted)?  $default,) {final _that = this;
switch (_that) {
case _PruneKeysResponse() when $default != null:
return $default(_that.mode,_that.dryRun,_that.matched,_that.deleted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PruneKeysResponse implements PruneKeysResponse {
  const _PruneKeysResponse({@JsonKey(name: 'mode') required this.mode, @JsonKey(name: 'dry_run') required this.dryRun, @JsonKey(name: 'matched') required this.matched, @JsonKey(name: 'deleted') required this.deleted});
  factory _PruneKeysResponse.fromJson(Map<String, dynamic> json) => _$PruneKeysResponseFromJson(json);

@override@JsonKey(name: 'mode') final  String mode;
@override@JsonKey(name: 'dry_run') final  bool dryRun;
@override@JsonKey(name: 'matched') final  int matched;
@override@JsonKey(name: 'deleted') final  int deleted;

/// Create a copy of PruneKeysResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PruneKeysResponseCopyWith<_PruneKeysResponse> get copyWith => __$PruneKeysResponseCopyWithImpl<_PruneKeysResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PruneKeysResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PruneKeysResponse&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.dryRun, dryRun) || other.dryRun == dryRun)&&(identical(other.matched, matched) || other.matched == matched)&&(identical(other.deleted, deleted) || other.deleted == deleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,dryRun,matched,deleted);

@override
String toString() {
  return 'PruneKeysResponse(mode: $mode, dryRun: $dryRun, matched: $matched, deleted: $deleted)';
}


}

/// @nodoc
abstract mixin class _$PruneKeysResponseCopyWith<$Res> implements $PruneKeysResponseCopyWith<$Res> {
  factory _$PruneKeysResponseCopyWith(_PruneKeysResponse value, $Res Function(_PruneKeysResponse) _then) = __$PruneKeysResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'mode') String mode,@JsonKey(name: 'dry_run') bool dryRun,@JsonKey(name: 'matched') int matched,@JsonKey(name: 'deleted') int deleted
});




}
/// @nodoc
class __$PruneKeysResponseCopyWithImpl<$Res>
    implements _$PruneKeysResponseCopyWith<$Res> {
  __$PruneKeysResponseCopyWithImpl(this._self, this._then);

  final _PruneKeysResponse _self;
  final $Res Function(_PruneKeysResponse) _then;

/// Create a copy of PruneKeysResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? dryRun = null,Object? matched = null,Object? deleted = null,}) {
  return _then(_PruneKeysResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,dryRun: null == dryRun ? _self.dryRun : dryRun // ignore: cast_nullable_to_non_nullable
as bool,matched: null == matched ? _self.matched : matched // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PruneOAuthClientsResponse {

@JsonKey(name: 'mode') String get mode;@JsonKey(name: 'dry_run') bool get dryRun;@JsonKey(name: 'matched') int get matched;@JsonKey(name: 'deleted') int get deleted;@JsonKey(name: 'grants_purged') int get grantsPurged;@JsonKey(name: 'tokens_purged') int get tokensPurged;
/// Create a copy of PruneOAuthClientsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PruneOAuthClientsResponseCopyWith<PruneOAuthClientsResponse> get copyWith => _$PruneOAuthClientsResponseCopyWithImpl<PruneOAuthClientsResponse>(this as PruneOAuthClientsResponse, _$identity);

  /// Serializes this PruneOAuthClientsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PruneOAuthClientsResponse&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.dryRun, dryRun) || other.dryRun == dryRun)&&(identical(other.matched, matched) || other.matched == matched)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.grantsPurged, grantsPurged) || other.grantsPurged == grantsPurged)&&(identical(other.tokensPurged, tokensPurged) || other.tokensPurged == tokensPurged));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,dryRun,matched,deleted,grantsPurged,tokensPurged);

@override
String toString() {
  return 'PruneOAuthClientsResponse(mode: $mode, dryRun: $dryRun, matched: $matched, deleted: $deleted, grantsPurged: $grantsPurged, tokensPurged: $tokensPurged)';
}


}

/// @nodoc
abstract mixin class $PruneOAuthClientsResponseCopyWith<$Res>  {
  factory $PruneOAuthClientsResponseCopyWith(PruneOAuthClientsResponse value, $Res Function(PruneOAuthClientsResponse) _then) = _$PruneOAuthClientsResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'mode') String mode,@JsonKey(name: 'dry_run') bool dryRun,@JsonKey(name: 'matched') int matched,@JsonKey(name: 'deleted') int deleted,@JsonKey(name: 'grants_purged') int grantsPurged,@JsonKey(name: 'tokens_purged') int tokensPurged
});




}
/// @nodoc
class _$PruneOAuthClientsResponseCopyWithImpl<$Res>
    implements $PruneOAuthClientsResponseCopyWith<$Res> {
  _$PruneOAuthClientsResponseCopyWithImpl(this._self, this._then);

  final PruneOAuthClientsResponse _self;
  final $Res Function(PruneOAuthClientsResponse) _then;

/// Create a copy of PruneOAuthClientsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? dryRun = null,Object? matched = null,Object? deleted = null,Object? grantsPurged = null,Object? tokensPurged = null,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,dryRun: null == dryRun ? _self.dryRun : dryRun // ignore: cast_nullable_to_non_nullable
as bool,matched: null == matched ? _self.matched : matched // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as int,grantsPurged: null == grantsPurged ? _self.grantsPurged : grantsPurged // ignore: cast_nullable_to_non_nullable
as int,tokensPurged: null == tokensPurged ? _self.tokensPurged : tokensPurged // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PruneOAuthClientsResponse].
extension PruneOAuthClientsResponsePatterns on PruneOAuthClientsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PruneOAuthClientsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PruneOAuthClientsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PruneOAuthClientsResponse value)  $default,){
final _that = this;
switch (_that) {
case _PruneOAuthClientsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PruneOAuthClientsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PruneOAuthClientsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'dry_run')  bool dryRun, @JsonKey(name: 'matched')  int matched, @JsonKey(name: 'deleted')  int deleted, @JsonKey(name: 'grants_purged')  int grantsPurged, @JsonKey(name: 'tokens_purged')  int tokensPurged)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PruneOAuthClientsResponse() when $default != null:
return $default(_that.mode,_that.dryRun,_that.matched,_that.deleted,_that.grantsPurged,_that.tokensPurged);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'dry_run')  bool dryRun, @JsonKey(name: 'matched')  int matched, @JsonKey(name: 'deleted')  int deleted, @JsonKey(name: 'grants_purged')  int grantsPurged, @JsonKey(name: 'tokens_purged')  int tokensPurged)  $default,) {final _that = this;
switch (_that) {
case _PruneOAuthClientsResponse():
return $default(_that.mode,_that.dryRun,_that.matched,_that.deleted,_that.grantsPurged,_that.tokensPurged);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'dry_run')  bool dryRun, @JsonKey(name: 'matched')  int matched, @JsonKey(name: 'deleted')  int deleted, @JsonKey(name: 'grants_purged')  int grantsPurged, @JsonKey(name: 'tokens_purged')  int tokensPurged)?  $default,) {final _that = this;
switch (_that) {
case _PruneOAuthClientsResponse() when $default != null:
return $default(_that.mode,_that.dryRun,_that.matched,_that.deleted,_that.grantsPurged,_that.tokensPurged);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PruneOAuthClientsResponse implements PruneOAuthClientsResponse {
  const _PruneOAuthClientsResponse({@JsonKey(name: 'mode') required this.mode, @JsonKey(name: 'dry_run') required this.dryRun, @JsonKey(name: 'matched') required this.matched, @JsonKey(name: 'deleted') required this.deleted, @JsonKey(name: 'grants_purged') required this.grantsPurged, @JsonKey(name: 'tokens_purged') required this.tokensPurged});
  factory _PruneOAuthClientsResponse.fromJson(Map<String, dynamic> json) => _$PruneOAuthClientsResponseFromJson(json);

@override@JsonKey(name: 'mode') final  String mode;
@override@JsonKey(name: 'dry_run') final  bool dryRun;
@override@JsonKey(name: 'matched') final  int matched;
@override@JsonKey(name: 'deleted') final  int deleted;
@override@JsonKey(name: 'grants_purged') final  int grantsPurged;
@override@JsonKey(name: 'tokens_purged') final  int tokensPurged;

/// Create a copy of PruneOAuthClientsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PruneOAuthClientsResponseCopyWith<_PruneOAuthClientsResponse> get copyWith => __$PruneOAuthClientsResponseCopyWithImpl<_PruneOAuthClientsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PruneOAuthClientsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PruneOAuthClientsResponse&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.dryRun, dryRun) || other.dryRun == dryRun)&&(identical(other.matched, matched) || other.matched == matched)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.grantsPurged, grantsPurged) || other.grantsPurged == grantsPurged)&&(identical(other.tokensPurged, tokensPurged) || other.tokensPurged == tokensPurged));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,dryRun,matched,deleted,grantsPurged,tokensPurged);

@override
String toString() {
  return 'PruneOAuthClientsResponse(mode: $mode, dryRun: $dryRun, matched: $matched, deleted: $deleted, grantsPurged: $grantsPurged, tokensPurged: $tokensPurged)';
}


}

/// @nodoc
abstract mixin class _$PruneOAuthClientsResponseCopyWith<$Res> implements $PruneOAuthClientsResponseCopyWith<$Res> {
  factory _$PruneOAuthClientsResponseCopyWith(_PruneOAuthClientsResponse value, $Res Function(_PruneOAuthClientsResponse) _then) = __$PruneOAuthClientsResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'mode') String mode,@JsonKey(name: 'dry_run') bool dryRun,@JsonKey(name: 'matched') int matched,@JsonKey(name: 'deleted') int deleted,@JsonKey(name: 'grants_purged') int grantsPurged,@JsonKey(name: 'tokens_purged') int tokensPurged
});




}
/// @nodoc
class __$PruneOAuthClientsResponseCopyWithImpl<$Res>
    implements _$PruneOAuthClientsResponseCopyWith<$Res> {
  __$PruneOAuthClientsResponseCopyWithImpl(this._self, this._then);

  final _PruneOAuthClientsResponse _self;
  final $Res Function(_PruneOAuthClientsResponse) _then;

/// Create a copy of PruneOAuthClientsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? dryRun = null,Object? matched = null,Object? deleted = null,Object? grantsPurged = null,Object? tokensPurged = null,}) {
  return _then(_PruneOAuthClientsResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,dryRun: null == dryRun ? _self.dryRun : dryRun // ignore: cast_nullable_to_non_nullable
as bool,matched: null == matched ? _self.matched : matched // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as int,grantsPurged: null == grantsPurged ? _self.grantsPurged : grantsPurged // ignore: cast_nullable_to_non_nullable
as int,tokensPurged: null == tokensPurged ? _self.tokensPurged : tokensPurged // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ReadSourceResponse {

@JsonKey(name: 'source') String get source;@JsonKey(name: 'source_format') String get sourceFormat;@JsonKey(name: 'script_profile') String get scriptProfile;@JsonKey(name: 'version_no') int get versionNo;@JsonKey(name: 'sanitizer_v') String get sanitizerV;@JsonKey(name: 'stripped') List<String> get stripped;@JsonKey(name: 'will_not_render') List<String> get willNotRender;@JsonKey(name: 'tags') List<String> get tags;@JsonKey(name: 'status') String get status;@JsonKey(name: 'unsanitized') bool get unsanitized;@JsonKey(name: 'source_sha256') String? get sourceSha256;@JsonKey(name: 'title') String? get title;@JsonKey(name: 'description') String? get description;@JsonKey(name: 'slug') String? get slug;@JsonKey(name: 'superseded_by') String? get supersededBy;
/// Create a copy of ReadSourceResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReadSourceResponseCopyWith<ReadSourceResponse> get copyWith => _$ReadSourceResponseCopyWithImpl<ReadSourceResponse>(this as ReadSourceResponse, _$identity);

  /// Serializes this ReadSourceResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReadSourceResponse&&(identical(other.source, source) || other.source == source)&&(identical(other.sourceFormat, sourceFormat) || other.sourceFormat == sourceFormat)&&(identical(other.scriptProfile, scriptProfile) || other.scriptProfile == scriptProfile)&&(identical(other.versionNo, versionNo) || other.versionNo == versionNo)&&(identical(other.sanitizerV, sanitizerV) || other.sanitizerV == sanitizerV)&&const DeepCollectionEquality().equals(other.stripped, stripped)&&const DeepCollectionEquality().equals(other.willNotRender, willNotRender)&&const DeepCollectionEquality().equals(other.tags, tags)&&(identical(other.status, status) || other.status == status)&&(identical(other.unsanitized, unsanitized) || other.unsanitized == unsanitized)&&(identical(other.sourceSha256, sourceSha256) || other.sourceSha256 == sourceSha256)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,source,sourceFormat,scriptProfile,versionNo,sanitizerV,const DeepCollectionEquality().hash(stripped),const DeepCollectionEquality().hash(willNotRender),const DeepCollectionEquality().hash(tags),status,unsanitized,sourceSha256,title,description,slug,supersededBy);

@override
String toString() {
  return 'ReadSourceResponse(source: $source, sourceFormat: $sourceFormat, scriptProfile: $scriptProfile, versionNo: $versionNo, sanitizerV: $sanitizerV, stripped: $stripped, willNotRender: $willNotRender, tags: $tags, status: $status, unsanitized: $unsanitized, sourceSha256: $sourceSha256, title: $title, description: $description, slug: $slug, supersededBy: $supersededBy)';
}


}

/// @nodoc
abstract mixin class $ReadSourceResponseCopyWith<$Res>  {
  factory $ReadSourceResponseCopyWith(ReadSourceResponse value, $Res Function(ReadSourceResponse) _then) = _$ReadSourceResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'source') String source,@JsonKey(name: 'source_format') String sourceFormat,@JsonKey(name: 'script_profile') String scriptProfile,@JsonKey(name: 'version_no') int versionNo,@JsonKey(name: 'sanitizer_v') String sanitizerV,@JsonKey(name: 'stripped') List<String> stripped,@JsonKey(name: 'will_not_render') List<String> willNotRender,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'status') String status,@JsonKey(name: 'unsanitized') bool unsanitized,@JsonKey(name: 'source_sha256') String? sourceSha256,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'superseded_by') String? supersededBy
});




}
/// @nodoc
class _$ReadSourceResponseCopyWithImpl<$Res>
    implements $ReadSourceResponseCopyWith<$Res> {
  _$ReadSourceResponseCopyWithImpl(this._self, this._then);

  final ReadSourceResponse _self;
  final $Res Function(ReadSourceResponse) _then;

/// Create a copy of ReadSourceResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? source = null,Object? sourceFormat = null,Object? scriptProfile = null,Object? versionNo = null,Object? sanitizerV = null,Object? stripped = null,Object? willNotRender = null,Object? tags = null,Object? status = null,Object? unsanitized = null,Object? sourceSha256 = freezed,Object? title = freezed,Object? description = freezed,Object? slug = freezed,Object? supersededBy = freezed,}) {
  return _then(_self.copyWith(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,sourceFormat: null == sourceFormat ? _self.sourceFormat : sourceFormat // ignore: cast_nullable_to_non_nullable
as String,scriptProfile: null == scriptProfile ? _self.scriptProfile : scriptProfile // ignore: cast_nullable_to_non_nullable
as String,versionNo: null == versionNo ? _self.versionNo : versionNo // ignore: cast_nullable_to_non_nullable
as int,sanitizerV: null == sanitizerV ? _self.sanitizerV : sanitizerV // ignore: cast_nullable_to_non_nullable
as String,stripped: null == stripped ? _self.stripped : stripped // ignore: cast_nullable_to_non_nullable
as List<String>,willNotRender: null == willNotRender ? _self.willNotRender : willNotRender // ignore: cast_nullable_to_non_nullable
as List<String>,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,unsanitized: null == unsanitized ? _self.unsanitized : unsanitized // ignore: cast_nullable_to_non_nullable
as bool,sourceSha256: freezed == sourceSha256 ? _self.sourceSha256 : sourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReadSourceResponse].
extension ReadSourceResponsePatterns on ReadSourceResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReadSourceResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReadSourceResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReadSourceResponse value)  $default,){
final _that = this;
switch (_that) {
case _ReadSourceResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReadSourceResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ReadSourceResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'source')  String source, @JsonKey(name: 'source_format')  String sourceFormat, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'version_no')  int versionNo, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'stripped')  List<String> stripped, @JsonKey(name: 'will_not_render')  List<String> willNotRender, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'unsanitized')  bool unsanitized, @JsonKey(name: 'source_sha256')  String? sourceSha256, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReadSourceResponse() when $default != null:
return $default(_that.source,_that.sourceFormat,_that.scriptProfile,_that.versionNo,_that.sanitizerV,_that.stripped,_that.willNotRender,_that.tags,_that.status,_that.unsanitized,_that.sourceSha256,_that.title,_that.description,_that.slug,_that.supersededBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'source')  String source, @JsonKey(name: 'source_format')  String sourceFormat, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'version_no')  int versionNo, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'stripped')  List<String> stripped, @JsonKey(name: 'will_not_render')  List<String> willNotRender, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'unsanitized')  bool unsanitized, @JsonKey(name: 'source_sha256')  String? sourceSha256, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy)  $default,) {final _that = this;
switch (_that) {
case _ReadSourceResponse():
return $default(_that.source,_that.sourceFormat,_that.scriptProfile,_that.versionNo,_that.sanitizerV,_that.stripped,_that.willNotRender,_that.tags,_that.status,_that.unsanitized,_that.sourceSha256,_that.title,_that.description,_that.slug,_that.supersededBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'source')  String source, @JsonKey(name: 'source_format')  String sourceFormat, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'version_no')  int versionNo, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'stripped')  List<String> stripped, @JsonKey(name: 'will_not_render')  List<String> willNotRender, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'unsanitized')  bool unsanitized, @JsonKey(name: 'source_sha256')  String? sourceSha256, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy)?  $default,) {final _that = this;
switch (_that) {
case _ReadSourceResponse() when $default != null:
return $default(_that.source,_that.sourceFormat,_that.scriptProfile,_that.versionNo,_that.sanitizerV,_that.stripped,_that.willNotRender,_that.tags,_that.status,_that.unsanitized,_that.sourceSha256,_that.title,_that.description,_that.slug,_that.supersededBy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReadSourceResponse implements ReadSourceResponse {
  const _ReadSourceResponse({@JsonKey(name: 'source') required this.source, @JsonKey(name: 'source_format') required this.sourceFormat, @JsonKey(name: 'script_profile') required this.scriptProfile, @JsonKey(name: 'version_no') required this.versionNo, @JsonKey(name: 'sanitizer_v') required this.sanitizerV, @JsonKey(name: 'stripped') required final  List<String> stripped, @JsonKey(name: 'will_not_render') required final  List<String> willNotRender, @JsonKey(name: 'tags') required final  List<String> tags, @JsonKey(name: 'status') required this.status, @JsonKey(name: 'unsanitized') required this.unsanitized, @JsonKey(name: 'source_sha256') this.sourceSha256, @JsonKey(name: 'title') this.title, @JsonKey(name: 'description') this.description, @JsonKey(name: 'slug') this.slug, @JsonKey(name: 'superseded_by') this.supersededBy}): _stripped = stripped,_willNotRender = willNotRender,_tags = tags;
  factory _ReadSourceResponse.fromJson(Map<String, dynamic> json) => _$ReadSourceResponseFromJson(json);

@override@JsonKey(name: 'source') final  String source;
@override@JsonKey(name: 'source_format') final  String sourceFormat;
@override@JsonKey(name: 'script_profile') final  String scriptProfile;
@override@JsonKey(name: 'version_no') final  int versionNo;
@override@JsonKey(name: 'sanitizer_v') final  String sanitizerV;
 final  List<String> _stripped;
@override@JsonKey(name: 'stripped') List<String> get stripped {
  if (_stripped is EqualUnmodifiableListView) return _stripped;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stripped);
}

 final  List<String> _willNotRender;
@override@JsonKey(name: 'will_not_render') List<String> get willNotRender {
  if (_willNotRender is EqualUnmodifiableListView) return _willNotRender;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_willNotRender);
}

 final  List<String> _tags;
@override@JsonKey(name: 'tags') List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey(name: 'status') final  String status;
@override@JsonKey(name: 'unsanitized') final  bool unsanitized;
@override@JsonKey(name: 'source_sha256') final  String? sourceSha256;
@override@JsonKey(name: 'title') final  String? title;
@override@JsonKey(name: 'description') final  String? description;
@override@JsonKey(name: 'slug') final  String? slug;
@override@JsonKey(name: 'superseded_by') final  String? supersededBy;

/// Create a copy of ReadSourceResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReadSourceResponseCopyWith<_ReadSourceResponse> get copyWith => __$ReadSourceResponseCopyWithImpl<_ReadSourceResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReadSourceResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReadSourceResponse&&(identical(other.source, source) || other.source == source)&&(identical(other.sourceFormat, sourceFormat) || other.sourceFormat == sourceFormat)&&(identical(other.scriptProfile, scriptProfile) || other.scriptProfile == scriptProfile)&&(identical(other.versionNo, versionNo) || other.versionNo == versionNo)&&(identical(other.sanitizerV, sanitizerV) || other.sanitizerV == sanitizerV)&&const DeepCollectionEquality().equals(other._stripped, _stripped)&&const DeepCollectionEquality().equals(other._willNotRender, _willNotRender)&&const DeepCollectionEquality().equals(other._tags, _tags)&&(identical(other.status, status) || other.status == status)&&(identical(other.unsanitized, unsanitized) || other.unsanitized == unsanitized)&&(identical(other.sourceSha256, sourceSha256) || other.sourceSha256 == sourceSha256)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,source,sourceFormat,scriptProfile,versionNo,sanitizerV,const DeepCollectionEquality().hash(_stripped),const DeepCollectionEquality().hash(_willNotRender),const DeepCollectionEquality().hash(_tags),status,unsanitized,sourceSha256,title,description,slug,supersededBy);

@override
String toString() {
  return 'ReadSourceResponse(source: $source, sourceFormat: $sourceFormat, scriptProfile: $scriptProfile, versionNo: $versionNo, sanitizerV: $sanitizerV, stripped: $stripped, willNotRender: $willNotRender, tags: $tags, status: $status, unsanitized: $unsanitized, sourceSha256: $sourceSha256, title: $title, description: $description, slug: $slug, supersededBy: $supersededBy)';
}


}

/// @nodoc
abstract mixin class _$ReadSourceResponseCopyWith<$Res> implements $ReadSourceResponseCopyWith<$Res> {
  factory _$ReadSourceResponseCopyWith(_ReadSourceResponse value, $Res Function(_ReadSourceResponse) _then) = __$ReadSourceResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'source') String source,@JsonKey(name: 'source_format') String sourceFormat,@JsonKey(name: 'script_profile') String scriptProfile,@JsonKey(name: 'version_no') int versionNo,@JsonKey(name: 'sanitizer_v') String sanitizerV,@JsonKey(name: 'stripped') List<String> stripped,@JsonKey(name: 'will_not_render') List<String> willNotRender,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'status') String status,@JsonKey(name: 'unsanitized') bool unsanitized,@JsonKey(name: 'source_sha256') String? sourceSha256,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'superseded_by') String? supersededBy
});




}
/// @nodoc
class __$ReadSourceResponseCopyWithImpl<$Res>
    implements _$ReadSourceResponseCopyWith<$Res> {
  __$ReadSourceResponseCopyWithImpl(this._self, this._then);

  final _ReadSourceResponse _self;
  final $Res Function(_ReadSourceResponse) _then;

/// Create a copy of ReadSourceResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = null,Object? sourceFormat = null,Object? scriptProfile = null,Object? versionNo = null,Object? sanitizerV = null,Object? stripped = null,Object? willNotRender = null,Object? tags = null,Object? status = null,Object? unsanitized = null,Object? sourceSha256 = freezed,Object? title = freezed,Object? description = freezed,Object? slug = freezed,Object? supersededBy = freezed,}) {
  return _then(_ReadSourceResponse(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,sourceFormat: null == sourceFormat ? _self.sourceFormat : sourceFormat // ignore: cast_nullable_to_non_nullable
as String,scriptProfile: null == scriptProfile ? _self.scriptProfile : scriptProfile // ignore: cast_nullable_to_non_nullable
as String,versionNo: null == versionNo ? _self.versionNo : versionNo // ignore: cast_nullable_to_non_nullable
as int,sanitizerV: null == sanitizerV ? _self.sanitizerV : sanitizerV // ignore: cast_nullable_to_non_nullable
as String,stripped: null == stripped ? _self._stripped : stripped // ignore: cast_nullable_to_non_nullable
as List<String>,willNotRender: null == willNotRender ? _self._willNotRender : willNotRender // ignore: cast_nullable_to_non_nullable
as List<String>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,unsanitized: null == unsanitized ? _self.unsanitized : unsanitized // ignore: cast_nullable_to_non_nullable
as bool,sourceSha256: freezed == sourceSha256 ? _self.sourceSha256 : sourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ReadTextResponse {

@JsonKey(name: 'text') String get text;@JsonKey(name: 'version_no') int get versionNo;@JsonKey(name: 'sanitizer_v') String get sanitizerV;@JsonKey(name: 'converter_v') String get converterV;@JsonKey(name: 'script_profile') String get scriptProfile;@JsonKey(name: 'tags') List<String> get tags;@JsonKey(name: 'status') String get status;@JsonKey(name: 'title') String? get title;@JsonKey(name: 'description') String? get description;@JsonKey(name: 'slug') String? get slug;@JsonKey(name: 'superseded_by') String? get supersededBy;
/// Create a copy of ReadTextResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReadTextResponseCopyWith<ReadTextResponse> get copyWith => _$ReadTextResponseCopyWithImpl<ReadTextResponse>(this as ReadTextResponse, _$identity);

  /// Serializes this ReadTextResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReadTextResponse&&(identical(other.text, text) || other.text == text)&&(identical(other.versionNo, versionNo) || other.versionNo == versionNo)&&(identical(other.sanitizerV, sanitizerV) || other.sanitizerV == sanitizerV)&&(identical(other.converterV, converterV) || other.converterV == converterV)&&(identical(other.scriptProfile, scriptProfile) || other.scriptProfile == scriptProfile)&&const DeepCollectionEquality().equals(other.tags, tags)&&(identical(other.status, status) || other.status == status)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,text,versionNo,sanitizerV,converterV,scriptProfile,const DeepCollectionEquality().hash(tags),status,title,description,slug,supersededBy);

@override
String toString() {
  return 'ReadTextResponse(text: $text, versionNo: $versionNo, sanitizerV: $sanitizerV, converterV: $converterV, scriptProfile: $scriptProfile, tags: $tags, status: $status, title: $title, description: $description, slug: $slug, supersededBy: $supersededBy)';
}


}

/// @nodoc
abstract mixin class $ReadTextResponseCopyWith<$Res>  {
  factory $ReadTextResponseCopyWith(ReadTextResponse value, $Res Function(ReadTextResponse) _then) = _$ReadTextResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'text') String text,@JsonKey(name: 'version_no') int versionNo,@JsonKey(name: 'sanitizer_v') String sanitizerV,@JsonKey(name: 'converter_v') String converterV,@JsonKey(name: 'script_profile') String scriptProfile,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'status') String status,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'superseded_by') String? supersededBy
});




}
/// @nodoc
class _$ReadTextResponseCopyWithImpl<$Res>
    implements $ReadTextResponseCopyWith<$Res> {
  _$ReadTextResponseCopyWithImpl(this._self, this._then);

  final ReadTextResponse _self;
  final $Res Function(ReadTextResponse) _then;

/// Create a copy of ReadTextResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? versionNo = null,Object? sanitizerV = null,Object? converterV = null,Object? scriptProfile = null,Object? tags = null,Object? status = null,Object? title = freezed,Object? description = freezed,Object? slug = freezed,Object? supersededBy = freezed,}) {
  return _then(_self.copyWith(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,versionNo: null == versionNo ? _self.versionNo : versionNo // ignore: cast_nullable_to_non_nullable
as int,sanitizerV: null == sanitizerV ? _self.sanitizerV : sanitizerV // ignore: cast_nullable_to_non_nullable
as String,converterV: null == converterV ? _self.converterV : converterV // ignore: cast_nullable_to_non_nullable
as String,scriptProfile: null == scriptProfile ? _self.scriptProfile : scriptProfile // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReadTextResponse].
extension ReadTextResponsePatterns on ReadTextResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReadTextResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReadTextResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReadTextResponse value)  $default,){
final _that = this;
switch (_that) {
case _ReadTextResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReadTextResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ReadTextResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'text')  String text, @JsonKey(name: 'version_no')  int versionNo, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'converter_v')  String converterV, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReadTextResponse() when $default != null:
return $default(_that.text,_that.versionNo,_that.sanitizerV,_that.converterV,_that.scriptProfile,_that.tags,_that.status,_that.title,_that.description,_that.slug,_that.supersededBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'text')  String text, @JsonKey(name: 'version_no')  int versionNo, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'converter_v')  String converterV, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy)  $default,) {final _that = this;
switch (_that) {
case _ReadTextResponse():
return $default(_that.text,_that.versionNo,_that.sanitizerV,_that.converterV,_that.scriptProfile,_that.tags,_that.status,_that.title,_that.description,_that.slug,_that.supersededBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'text')  String text, @JsonKey(name: 'version_no')  int versionNo, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'converter_v')  String converterV, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy)?  $default,) {final _that = this;
switch (_that) {
case _ReadTextResponse() when $default != null:
return $default(_that.text,_that.versionNo,_that.sanitizerV,_that.converterV,_that.scriptProfile,_that.tags,_that.status,_that.title,_that.description,_that.slug,_that.supersededBy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReadTextResponse implements ReadTextResponse {
  const _ReadTextResponse({@JsonKey(name: 'text') required this.text, @JsonKey(name: 'version_no') required this.versionNo, @JsonKey(name: 'sanitizer_v') required this.sanitizerV, @JsonKey(name: 'converter_v') required this.converterV, @JsonKey(name: 'script_profile') required this.scriptProfile, @JsonKey(name: 'tags') required final  List<String> tags, @JsonKey(name: 'status') required this.status, @JsonKey(name: 'title') this.title, @JsonKey(name: 'description') this.description, @JsonKey(name: 'slug') this.slug, @JsonKey(name: 'superseded_by') this.supersededBy}): _tags = tags;
  factory _ReadTextResponse.fromJson(Map<String, dynamic> json) => _$ReadTextResponseFromJson(json);

@override@JsonKey(name: 'text') final  String text;
@override@JsonKey(name: 'version_no') final  int versionNo;
@override@JsonKey(name: 'sanitizer_v') final  String sanitizerV;
@override@JsonKey(name: 'converter_v') final  String converterV;
@override@JsonKey(name: 'script_profile') final  String scriptProfile;
 final  List<String> _tags;
@override@JsonKey(name: 'tags') List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey(name: 'status') final  String status;
@override@JsonKey(name: 'title') final  String? title;
@override@JsonKey(name: 'description') final  String? description;
@override@JsonKey(name: 'slug') final  String? slug;
@override@JsonKey(name: 'superseded_by') final  String? supersededBy;

/// Create a copy of ReadTextResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReadTextResponseCopyWith<_ReadTextResponse> get copyWith => __$ReadTextResponseCopyWithImpl<_ReadTextResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReadTextResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReadTextResponse&&(identical(other.text, text) || other.text == text)&&(identical(other.versionNo, versionNo) || other.versionNo == versionNo)&&(identical(other.sanitizerV, sanitizerV) || other.sanitizerV == sanitizerV)&&(identical(other.converterV, converterV) || other.converterV == converterV)&&(identical(other.scriptProfile, scriptProfile) || other.scriptProfile == scriptProfile)&&const DeepCollectionEquality().equals(other._tags, _tags)&&(identical(other.status, status) || other.status == status)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,text,versionNo,sanitizerV,converterV,scriptProfile,const DeepCollectionEquality().hash(_tags),status,title,description,slug,supersededBy);

@override
String toString() {
  return 'ReadTextResponse(text: $text, versionNo: $versionNo, sanitizerV: $sanitizerV, converterV: $converterV, scriptProfile: $scriptProfile, tags: $tags, status: $status, title: $title, description: $description, slug: $slug, supersededBy: $supersededBy)';
}


}

/// @nodoc
abstract mixin class _$ReadTextResponseCopyWith<$Res> implements $ReadTextResponseCopyWith<$Res> {
  factory _$ReadTextResponseCopyWith(_ReadTextResponse value, $Res Function(_ReadTextResponse) _then) = __$ReadTextResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'text') String text,@JsonKey(name: 'version_no') int versionNo,@JsonKey(name: 'sanitizer_v') String sanitizerV,@JsonKey(name: 'converter_v') String converterV,@JsonKey(name: 'script_profile') String scriptProfile,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'status') String status,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'superseded_by') String? supersededBy
});




}
/// @nodoc
class __$ReadTextResponseCopyWithImpl<$Res>
    implements _$ReadTextResponseCopyWith<$Res> {
  __$ReadTextResponseCopyWithImpl(this._self, this._then);

  final _ReadTextResponse _self;
  final $Res Function(_ReadTextResponse) _then;

/// Create a copy of ReadTextResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? versionNo = null,Object? sanitizerV = null,Object? converterV = null,Object? scriptProfile = null,Object? tags = null,Object? status = null,Object? title = freezed,Object? description = freezed,Object? slug = freezed,Object? supersededBy = freezed,}) {
  return _then(_ReadTextResponse(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,versionNo: null == versionNo ? _self.versionNo : versionNo // ignore: cast_nullable_to_non_nullable
as int,sanitizerV: null == sanitizerV ? _self.sanitizerV : sanitizerV // ignore: cast_nullable_to_non_nullable
as String,converterV: null == converterV ? _self.converterV : converterV // ignore: cast_nullable_to_non_nullable
as String,scriptProfile: null == scriptProfile ? _self.scriptProfile : scriptProfile // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RedirectTarget {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'slug') String? get slug;@JsonKey(name: 'title') String? get title;
/// Create a copy of RedirectTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RedirectTargetCopyWith<RedirectTarget> get copyWith => _$RedirectTargetCopyWithImpl<RedirectTarget>(this as RedirectTarget, _$identity);

  /// Serializes this RedirectTarget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RedirectTarget&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,slug,title);

@override
String toString() {
  return 'RedirectTarget(publicId: $publicId, slug: $slug, title: $title)';
}


}

/// @nodoc
abstract mixin class $RedirectTargetCopyWith<$Res>  {
  factory $RedirectTargetCopyWith(RedirectTarget value, $Res Function(RedirectTarget) _then) = _$RedirectTargetCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'title') String? title
});




}
/// @nodoc
class _$RedirectTargetCopyWithImpl<$Res>
    implements $RedirectTargetCopyWith<$Res> {
  _$RedirectTargetCopyWithImpl(this._self, this._then);

  final RedirectTarget _self;
  final $Res Function(RedirectTarget) _then;

/// Create a copy of RedirectTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? slug = freezed,Object? title = freezed,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RedirectTarget].
extension RedirectTargetPatterns on RedirectTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RedirectTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RedirectTarget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RedirectTarget value)  $default,){
final _that = this;
switch (_that) {
case _RedirectTarget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RedirectTarget value)?  $default,){
final _that = this;
switch (_that) {
case _RedirectTarget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'title')  String? title)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RedirectTarget() when $default != null:
return $default(_that.publicId,_that.slug,_that.title);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'title')  String? title)  $default,) {final _that = this;
switch (_that) {
case _RedirectTarget():
return $default(_that.publicId,_that.slug,_that.title);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'title')  String? title)?  $default,) {final _that = this;
switch (_that) {
case _RedirectTarget() when $default != null:
return $default(_that.publicId,_that.slug,_that.title);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RedirectTarget implements RedirectTarget {
  const _RedirectTarget({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'slug') this.slug, @JsonKey(name: 'title') this.title});
  factory _RedirectTarget.fromJson(Map<String, dynamic> json) => _$RedirectTargetFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'slug') final  String? slug;
@override@JsonKey(name: 'title') final  String? title;

/// Create a copy of RedirectTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RedirectTargetCopyWith<_RedirectTarget> get copyWith => __$RedirectTargetCopyWithImpl<_RedirectTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RedirectTargetToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RedirectTarget&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,slug,title);

@override
String toString() {
  return 'RedirectTarget(publicId: $publicId, slug: $slug, title: $title)';
}


}

/// @nodoc
abstract mixin class _$RedirectTargetCopyWith<$Res> implements $RedirectTargetCopyWith<$Res> {
  factory _$RedirectTargetCopyWith(_RedirectTarget value, $Res Function(_RedirectTarget) _then) = __$RedirectTargetCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'title') String? title
});




}
/// @nodoc
class __$RedirectTargetCopyWithImpl<$Res>
    implements _$RedirectTargetCopyWith<$Res> {
  __$RedirectTargetCopyWithImpl(this._self, this._then);

  final _RedirectTarget _self;
  final $Res Function(_RedirectTarget) _then;

/// Create a copy of RedirectTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? slug = freezed,Object? title = freezed,}) {
  return _then(_RedirectTarget(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ReleaseSlugTombstoneResponse {

@JsonKey(name: 'released') bool get released;@JsonKey(name: 'slug') String get slug;
/// Create a copy of ReleaseSlugTombstoneResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReleaseSlugTombstoneResponseCopyWith<ReleaseSlugTombstoneResponse> get copyWith => _$ReleaseSlugTombstoneResponseCopyWithImpl<ReleaseSlugTombstoneResponse>(this as ReleaseSlugTombstoneResponse, _$identity);

  /// Serializes this ReleaseSlugTombstoneResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReleaseSlugTombstoneResponse&&(identical(other.released, released) || other.released == released)&&(identical(other.slug, slug) || other.slug == slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,released,slug);

@override
String toString() {
  return 'ReleaseSlugTombstoneResponse(released: $released, slug: $slug)';
}


}

/// @nodoc
abstract mixin class $ReleaseSlugTombstoneResponseCopyWith<$Res>  {
  factory $ReleaseSlugTombstoneResponseCopyWith(ReleaseSlugTombstoneResponse value, $Res Function(ReleaseSlugTombstoneResponse) _then) = _$ReleaseSlugTombstoneResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'released') bool released,@JsonKey(name: 'slug') String slug
});




}
/// @nodoc
class _$ReleaseSlugTombstoneResponseCopyWithImpl<$Res>
    implements $ReleaseSlugTombstoneResponseCopyWith<$Res> {
  _$ReleaseSlugTombstoneResponseCopyWithImpl(this._self, this._then);

  final ReleaseSlugTombstoneResponse _self;
  final $Res Function(ReleaseSlugTombstoneResponse) _then;

/// Create a copy of ReleaseSlugTombstoneResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? released = null,Object? slug = null,}) {
  return _then(_self.copyWith(
released: null == released ? _self.released : released // ignore: cast_nullable_to_non_nullable
as bool,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReleaseSlugTombstoneResponse].
extension ReleaseSlugTombstoneResponsePatterns on ReleaseSlugTombstoneResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReleaseSlugTombstoneResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReleaseSlugTombstoneResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReleaseSlugTombstoneResponse value)  $default,){
final _that = this;
switch (_that) {
case _ReleaseSlugTombstoneResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReleaseSlugTombstoneResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ReleaseSlugTombstoneResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'released')  bool released, @JsonKey(name: 'slug')  String slug)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReleaseSlugTombstoneResponse() when $default != null:
return $default(_that.released,_that.slug);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'released')  bool released, @JsonKey(name: 'slug')  String slug)  $default,) {final _that = this;
switch (_that) {
case _ReleaseSlugTombstoneResponse():
return $default(_that.released,_that.slug);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'released')  bool released, @JsonKey(name: 'slug')  String slug)?  $default,) {final _that = this;
switch (_that) {
case _ReleaseSlugTombstoneResponse() when $default != null:
return $default(_that.released,_that.slug);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReleaseSlugTombstoneResponse implements ReleaseSlugTombstoneResponse {
  const _ReleaseSlugTombstoneResponse({@JsonKey(name: 'released') required this.released, @JsonKey(name: 'slug') required this.slug});
  factory _ReleaseSlugTombstoneResponse.fromJson(Map<String, dynamic> json) => _$ReleaseSlugTombstoneResponseFromJson(json);

@override@JsonKey(name: 'released') final  bool released;
@override@JsonKey(name: 'slug') final  String slug;

/// Create a copy of ReleaseSlugTombstoneResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReleaseSlugTombstoneResponseCopyWith<_ReleaseSlugTombstoneResponse> get copyWith => __$ReleaseSlugTombstoneResponseCopyWithImpl<_ReleaseSlugTombstoneResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReleaseSlugTombstoneResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReleaseSlugTombstoneResponse&&(identical(other.released, released) || other.released == released)&&(identical(other.slug, slug) || other.slug == slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,released,slug);

@override
String toString() {
  return 'ReleaseSlugTombstoneResponse(released: $released, slug: $slug)';
}


}

/// @nodoc
abstract mixin class _$ReleaseSlugTombstoneResponseCopyWith<$Res> implements $ReleaseSlugTombstoneResponseCopyWith<$Res> {
  factory _$ReleaseSlugTombstoneResponseCopyWith(_ReleaseSlugTombstoneResponse value, $Res Function(_ReleaseSlugTombstoneResponse) _then) = __$ReleaseSlugTombstoneResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'released') bool released,@JsonKey(name: 'slug') String slug
});




}
/// @nodoc
class __$ReleaseSlugTombstoneResponseCopyWithImpl<$Res>
    implements _$ReleaseSlugTombstoneResponseCopyWith<$Res> {
  __$ReleaseSlugTombstoneResponseCopyWithImpl(this._self, this._then);

  final _ReleaseSlugTombstoneResponse _self;
  final $Res Function(_ReleaseSlugTombstoneResponse) _then;

/// Create a copy of ReleaseSlugTombstoneResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? released = null,Object? slug = null,}) {
  return _then(_ReleaseSlugTombstoneResponse(
released: null == released ? _self.released : released // ignore: cast_nullable_to_non_nullable
as bool,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ResolveNoteResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'open_notes_for_agent') int get openNotesForAgent;@JsonKey(name: 'open_notes_for_operator') int get openNotesForOperator;@JsonKey(name: 'note_id') String get noteId;@JsonKey(name: 'resolved_at') DateTime get resolvedAt;
/// Create a copy of ResolveNoteResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResolveNoteResponseCopyWith<ResolveNoteResponse> get copyWith => _$ResolveNoteResponseCopyWithImpl<ResolveNoteResponse>(this as ResolveNoteResponse, _$identity);

  /// Serializes this ResolveNoteResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResolveNoteResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,openNotesForAgent,openNotesForOperator,noteId,resolvedAt);

@override
String toString() {
  return 'ResolveNoteResponse(publicId: $publicId, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, noteId: $noteId, resolvedAt: $resolvedAt)';
}


}

/// @nodoc
abstract mixin class $ResolveNoteResponseCopyWith<$Res>  {
  factory $ResolveNoteResponseCopyWith(ResolveNoteResponse value, $Res Function(ResolveNoteResponse) _then) = _$ResolveNoteResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'note_id') String noteId,@JsonKey(name: 'resolved_at') DateTime resolvedAt
});




}
/// @nodoc
class _$ResolveNoteResponseCopyWithImpl<$Res>
    implements $ResolveNoteResponseCopyWith<$Res> {
  _$ResolveNoteResponseCopyWithImpl(this._self, this._then);

  final ResolveNoteResponse _self;
  final $Res Function(ResolveNoteResponse) _then;

/// Create a copy of ResolveNoteResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? noteId = null,Object? resolvedAt = null,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,noteId: null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: null == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ResolveNoteResponse].
extension ResolveNoteResponsePatterns on ResolveNoteResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ResolveNoteResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ResolveNoteResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ResolveNoteResponse value)  $default,){
final _that = this;
switch (_that) {
case _ResolveNoteResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ResolveNoteResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ResolveNoteResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'note_id')  String noteId, @JsonKey(name: 'resolved_at')  DateTime resolvedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ResolveNoteResponse() when $default != null:
return $default(_that.publicId,_that.openNotesForAgent,_that.openNotesForOperator,_that.noteId,_that.resolvedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'note_id')  String noteId, @JsonKey(name: 'resolved_at')  DateTime resolvedAt)  $default,) {final _that = this;
switch (_that) {
case _ResolveNoteResponse():
return $default(_that.publicId,_that.openNotesForAgent,_that.openNotesForOperator,_that.noteId,_that.resolvedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'note_id')  String noteId, @JsonKey(name: 'resolved_at')  DateTime resolvedAt)?  $default,) {final _that = this;
switch (_that) {
case _ResolveNoteResponse() when $default != null:
return $default(_that.publicId,_that.openNotesForAgent,_that.openNotesForOperator,_that.noteId,_that.resolvedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ResolveNoteResponse implements ResolveNoteResponse {
  const _ResolveNoteResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'open_notes_for_agent') required this.openNotesForAgent, @JsonKey(name: 'open_notes_for_operator') required this.openNotesForOperator, @JsonKey(name: 'note_id') required this.noteId, @JsonKey(name: 'resolved_at') required this.resolvedAt});
  factory _ResolveNoteResponse.fromJson(Map<String, dynamic> json) => _$ResolveNoteResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'open_notes_for_agent') final  int openNotesForAgent;
@override@JsonKey(name: 'open_notes_for_operator') final  int openNotesForOperator;
@override@JsonKey(name: 'note_id') final  String noteId;
@override@JsonKey(name: 'resolved_at') final  DateTime resolvedAt;

/// Create a copy of ResolveNoteResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResolveNoteResponseCopyWith<_ResolveNoteResponse> get copyWith => __$ResolveNoteResponseCopyWithImpl<_ResolveNoteResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ResolveNoteResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResolveNoteResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,openNotesForAgent,openNotesForOperator,noteId,resolvedAt);

@override
String toString() {
  return 'ResolveNoteResponse(publicId: $publicId, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, noteId: $noteId, resolvedAt: $resolvedAt)';
}


}

/// @nodoc
abstract mixin class _$ResolveNoteResponseCopyWith<$Res> implements $ResolveNoteResponseCopyWith<$Res> {
  factory _$ResolveNoteResponseCopyWith(_ResolveNoteResponse value, $Res Function(_ResolveNoteResponse) _then) = __$ResolveNoteResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'note_id') String noteId,@JsonKey(name: 'resolved_at') DateTime resolvedAt
});




}
/// @nodoc
class __$ResolveNoteResponseCopyWithImpl<$Res>
    implements _$ResolveNoteResponseCopyWith<$Res> {
  __$ResolveNoteResponseCopyWithImpl(this._self, this._then);

  final _ResolveNoteResponse _self;
  final $Res Function(_ResolveNoteResponse) _then;

/// Create a copy of ResolveNoteResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? noteId = null,Object? resolvedAt = null,}) {
  return _then(_ResolveNoteResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,noteId: null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: null == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$RestoreReport {

@JsonKey(name: 'mode') String get mode;@JsonKey(name: 'on_conflict') String get onConflict;@JsonKey(name: 'ok') bool get ok;@JsonKey(name: 'records') int get records;@JsonKey(name: 'document_links') int get documentLinks;@JsonKey(name: 'outcomes') List<RestoreReportOutcomes> get outcomes;@JsonKey(name: 'summary') RestoreReportSummary get summary;@JsonKey(name: 'aborted') String? get aborted;
/// Create a copy of RestoreReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RestoreReportCopyWith<RestoreReport> get copyWith => _$RestoreReportCopyWithImpl<RestoreReport>(this as RestoreReport, _$identity);

  /// Serializes this RestoreReport to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestoreReport&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.onConflict, onConflict) || other.onConflict == onConflict)&&(identical(other.ok, ok) || other.ok == ok)&&(identical(other.records, records) || other.records == records)&&(identical(other.documentLinks, documentLinks) || other.documentLinks == documentLinks)&&const DeepCollectionEquality().equals(other.outcomes, outcomes)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.aborted, aborted) || other.aborted == aborted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,onConflict,ok,records,documentLinks,const DeepCollectionEquality().hash(outcomes),summary,aborted);

@override
String toString() {
  return 'RestoreReport(mode: $mode, onConflict: $onConflict, ok: $ok, records: $records, documentLinks: $documentLinks, outcomes: $outcomes, summary: $summary, aborted: $aborted)';
}


}

/// @nodoc
abstract mixin class $RestoreReportCopyWith<$Res>  {
  factory $RestoreReportCopyWith(RestoreReport value, $Res Function(RestoreReport) _then) = _$RestoreReportCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'mode') String mode,@JsonKey(name: 'on_conflict') String onConflict,@JsonKey(name: 'ok') bool ok,@JsonKey(name: 'records') int records,@JsonKey(name: 'document_links') int documentLinks,@JsonKey(name: 'outcomes') List<RestoreReportOutcomes> outcomes,@JsonKey(name: 'summary') RestoreReportSummary summary,@JsonKey(name: 'aborted') String? aborted
});


$RestoreReportSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$RestoreReportCopyWithImpl<$Res>
    implements $RestoreReportCopyWith<$Res> {
  _$RestoreReportCopyWithImpl(this._self, this._then);

  final RestoreReport _self;
  final $Res Function(RestoreReport) _then;

/// Create a copy of RestoreReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? onConflict = null,Object? ok = null,Object? records = null,Object? documentLinks = null,Object? outcomes = null,Object? summary = null,Object? aborted = freezed,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,onConflict: null == onConflict ? _self.onConflict : onConflict // ignore: cast_nullable_to_non_nullable
as String,ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,records: null == records ? _self.records : records // ignore: cast_nullable_to_non_nullable
as int,documentLinks: null == documentLinks ? _self.documentLinks : documentLinks // ignore: cast_nullable_to_non_nullable
as int,outcomes: null == outcomes ? _self.outcomes : outcomes // ignore: cast_nullable_to_non_nullable
as List<RestoreReportOutcomes>,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as RestoreReportSummary,aborted: freezed == aborted ? _self.aborted : aborted // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of RestoreReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RestoreReportSummaryCopyWith<$Res> get summary {
  
  return $RestoreReportSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [RestoreReport].
extension RestoreReportPatterns on RestoreReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RestoreReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RestoreReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RestoreReport value)  $default,){
final _that = this;
switch (_that) {
case _RestoreReport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RestoreReport value)?  $default,){
final _that = this;
switch (_that) {
case _RestoreReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'on_conflict')  String onConflict, @JsonKey(name: 'ok')  bool ok, @JsonKey(name: 'records')  int records, @JsonKey(name: 'document_links')  int documentLinks, @JsonKey(name: 'outcomes')  List<RestoreReportOutcomes> outcomes, @JsonKey(name: 'summary')  RestoreReportSummary summary, @JsonKey(name: 'aborted')  String? aborted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RestoreReport() when $default != null:
return $default(_that.mode,_that.onConflict,_that.ok,_that.records,_that.documentLinks,_that.outcomes,_that.summary,_that.aborted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'on_conflict')  String onConflict, @JsonKey(name: 'ok')  bool ok, @JsonKey(name: 'records')  int records, @JsonKey(name: 'document_links')  int documentLinks, @JsonKey(name: 'outcomes')  List<RestoreReportOutcomes> outcomes, @JsonKey(name: 'summary')  RestoreReportSummary summary, @JsonKey(name: 'aborted')  String? aborted)  $default,) {final _that = this;
switch (_that) {
case _RestoreReport():
return $default(_that.mode,_that.onConflict,_that.ok,_that.records,_that.documentLinks,_that.outcomes,_that.summary,_that.aborted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'mode')  String mode, @JsonKey(name: 'on_conflict')  String onConflict, @JsonKey(name: 'ok')  bool ok, @JsonKey(name: 'records')  int records, @JsonKey(name: 'document_links')  int documentLinks, @JsonKey(name: 'outcomes')  List<RestoreReportOutcomes> outcomes, @JsonKey(name: 'summary')  RestoreReportSummary summary, @JsonKey(name: 'aborted')  String? aborted)?  $default,) {final _that = this;
switch (_that) {
case _RestoreReport() when $default != null:
return $default(_that.mode,_that.onConflict,_that.ok,_that.records,_that.documentLinks,_that.outcomes,_that.summary,_that.aborted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RestoreReport implements RestoreReport {
  const _RestoreReport({@JsonKey(name: 'mode') required this.mode, @JsonKey(name: 'on_conflict') required this.onConflict, @JsonKey(name: 'ok') required this.ok, @JsonKey(name: 'records') required this.records, @JsonKey(name: 'document_links') required this.documentLinks, @JsonKey(name: 'outcomes') required final  List<RestoreReportOutcomes> outcomes, @JsonKey(name: 'summary') required this.summary, @JsonKey(name: 'aborted') this.aborted}): _outcomes = outcomes;
  factory _RestoreReport.fromJson(Map<String, dynamic> json) => _$RestoreReportFromJson(json);

@override@JsonKey(name: 'mode') final  String mode;
@override@JsonKey(name: 'on_conflict') final  String onConflict;
@override@JsonKey(name: 'ok') final  bool ok;
@override@JsonKey(name: 'records') final  int records;
@override@JsonKey(name: 'document_links') final  int documentLinks;
 final  List<RestoreReportOutcomes> _outcomes;
@override@JsonKey(name: 'outcomes') List<RestoreReportOutcomes> get outcomes {
  if (_outcomes is EqualUnmodifiableListView) return _outcomes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_outcomes);
}

@override@JsonKey(name: 'summary') final  RestoreReportSummary summary;
@override@JsonKey(name: 'aborted') final  String? aborted;

/// Create a copy of RestoreReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RestoreReportCopyWith<_RestoreReport> get copyWith => __$RestoreReportCopyWithImpl<_RestoreReport>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RestoreReportToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RestoreReport&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.onConflict, onConflict) || other.onConflict == onConflict)&&(identical(other.ok, ok) || other.ok == ok)&&(identical(other.records, records) || other.records == records)&&(identical(other.documentLinks, documentLinks) || other.documentLinks == documentLinks)&&const DeepCollectionEquality().equals(other._outcomes, _outcomes)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.aborted, aborted) || other.aborted == aborted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,onConflict,ok,records,documentLinks,const DeepCollectionEquality().hash(_outcomes),summary,aborted);

@override
String toString() {
  return 'RestoreReport(mode: $mode, onConflict: $onConflict, ok: $ok, records: $records, documentLinks: $documentLinks, outcomes: $outcomes, summary: $summary, aborted: $aborted)';
}


}

/// @nodoc
abstract mixin class _$RestoreReportCopyWith<$Res> implements $RestoreReportCopyWith<$Res> {
  factory _$RestoreReportCopyWith(_RestoreReport value, $Res Function(_RestoreReport) _then) = __$RestoreReportCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'mode') String mode,@JsonKey(name: 'on_conflict') String onConflict,@JsonKey(name: 'ok') bool ok,@JsonKey(name: 'records') int records,@JsonKey(name: 'document_links') int documentLinks,@JsonKey(name: 'outcomes') List<RestoreReportOutcomes> outcomes,@JsonKey(name: 'summary') RestoreReportSummary summary,@JsonKey(name: 'aborted') String? aborted
});


@override $RestoreReportSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class __$RestoreReportCopyWithImpl<$Res>
    implements _$RestoreReportCopyWith<$Res> {
  __$RestoreReportCopyWithImpl(this._self, this._then);

  final _RestoreReport _self;
  final $Res Function(_RestoreReport) _then;

/// Create a copy of RestoreReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? onConflict = null,Object? ok = null,Object? records = null,Object? documentLinks = null,Object? outcomes = null,Object? summary = null,Object? aborted = freezed,}) {
  return _then(_RestoreReport(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,onConflict: null == onConflict ? _self.onConflict : onConflict // ignore: cast_nullable_to_non_nullable
as String,ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,records: null == records ? _self.records : records // ignore: cast_nullable_to_non_nullable
as int,documentLinks: null == documentLinks ? _self.documentLinks : documentLinks // ignore: cast_nullable_to_non_nullable
as int,outcomes: null == outcomes ? _self._outcomes : outcomes // ignore: cast_nullable_to_non_nullable
as List<RestoreReportOutcomes>,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as RestoreReportSummary,aborted: freezed == aborted ? _self.aborted : aborted // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of RestoreReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RestoreReportSummaryCopyWith<$Res> get summary {
  
  return $RestoreReportSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// @nodoc
mixin _$RestoreReportOutcomes {

@JsonKey(name: 'line') int get line;@JsonKey(name: 'action') String get action;@JsonKey(name: 'kind') String? get kind;@JsonKey(name: 'key') String? get key;@JsonKey(name: 'reason') String? get reason;@JsonKey(name: 'notes') List<String>? get notes;
/// Create a copy of RestoreReportOutcomes
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RestoreReportOutcomesCopyWith<RestoreReportOutcomes> get copyWith => _$RestoreReportOutcomesCopyWithImpl<RestoreReportOutcomes>(this as RestoreReportOutcomes, _$identity);

  /// Serializes this RestoreReportOutcomes to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestoreReportOutcomes&&(identical(other.line, line) || other.line == line)&&(identical(other.action, action) || other.action == action)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.key, key) || other.key == key)&&(identical(other.reason, reason) || other.reason == reason)&&const DeepCollectionEquality().equals(other.notes, notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,line,action,kind,key,reason,const DeepCollectionEquality().hash(notes));

@override
String toString() {
  return 'RestoreReportOutcomes(line: $line, action: $action, kind: $kind, key: $key, reason: $reason, notes: $notes)';
}


}

/// @nodoc
abstract mixin class $RestoreReportOutcomesCopyWith<$Res>  {
  factory $RestoreReportOutcomesCopyWith(RestoreReportOutcomes value, $Res Function(RestoreReportOutcomes) _then) = _$RestoreReportOutcomesCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'line') int line,@JsonKey(name: 'action') String action,@JsonKey(name: 'kind') String? kind,@JsonKey(name: 'key') String? key,@JsonKey(name: 'reason') String? reason,@JsonKey(name: 'notes') List<String>? notes
});




}
/// @nodoc
class _$RestoreReportOutcomesCopyWithImpl<$Res>
    implements $RestoreReportOutcomesCopyWith<$Res> {
  _$RestoreReportOutcomesCopyWithImpl(this._self, this._then);

  final RestoreReportOutcomes _self;
  final $Res Function(RestoreReportOutcomes) _then;

/// Create a copy of RestoreReportOutcomes
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? line = null,Object? action = null,Object? kind = freezed,Object? key = freezed,Object? reason = freezed,Object? notes = freezed,}) {
  return _then(_self.copyWith(
line: null == line ? _self.line : line // ignore: cast_nullable_to_non_nullable
as int,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [RestoreReportOutcomes].
extension RestoreReportOutcomesPatterns on RestoreReportOutcomes {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RestoreReportOutcomes value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RestoreReportOutcomes() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RestoreReportOutcomes value)  $default,){
final _that = this;
switch (_that) {
case _RestoreReportOutcomes():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RestoreReportOutcomes value)?  $default,){
final _that = this;
switch (_that) {
case _RestoreReportOutcomes() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'line')  int line, @JsonKey(name: 'action')  String action, @JsonKey(name: 'kind')  String? kind, @JsonKey(name: 'key')  String? key, @JsonKey(name: 'reason')  String? reason, @JsonKey(name: 'notes')  List<String>? notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RestoreReportOutcomes() when $default != null:
return $default(_that.line,_that.action,_that.kind,_that.key,_that.reason,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'line')  int line, @JsonKey(name: 'action')  String action, @JsonKey(name: 'kind')  String? kind, @JsonKey(name: 'key')  String? key, @JsonKey(name: 'reason')  String? reason, @JsonKey(name: 'notes')  List<String>? notes)  $default,) {final _that = this;
switch (_that) {
case _RestoreReportOutcomes():
return $default(_that.line,_that.action,_that.kind,_that.key,_that.reason,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'line')  int line, @JsonKey(name: 'action')  String action, @JsonKey(name: 'kind')  String? kind, @JsonKey(name: 'key')  String? key, @JsonKey(name: 'reason')  String? reason, @JsonKey(name: 'notes')  List<String>? notes)?  $default,) {final _that = this;
switch (_that) {
case _RestoreReportOutcomes() when $default != null:
return $default(_that.line,_that.action,_that.kind,_that.key,_that.reason,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RestoreReportOutcomes implements RestoreReportOutcomes {
  const _RestoreReportOutcomes({@JsonKey(name: 'line') required this.line, @JsonKey(name: 'action') required this.action, @JsonKey(name: 'kind') this.kind, @JsonKey(name: 'key') this.key, @JsonKey(name: 'reason') this.reason, @JsonKey(name: 'notes') final  List<String>? notes}): _notes = notes;
  factory _RestoreReportOutcomes.fromJson(Map<String, dynamic> json) => _$RestoreReportOutcomesFromJson(json);

@override@JsonKey(name: 'line') final  int line;
@override@JsonKey(name: 'action') final  String action;
@override@JsonKey(name: 'kind') final  String? kind;
@override@JsonKey(name: 'key') final  String? key;
@override@JsonKey(name: 'reason') final  String? reason;
 final  List<String>? _notes;
@override@JsonKey(name: 'notes') List<String>? get notes {
  final value = _notes;
  if (value == null) return null;
  if (_notes is EqualUnmodifiableListView) return _notes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of RestoreReportOutcomes
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RestoreReportOutcomesCopyWith<_RestoreReportOutcomes> get copyWith => __$RestoreReportOutcomesCopyWithImpl<_RestoreReportOutcomes>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RestoreReportOutcomesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RestoreReportOutcomes&&(identical(other.line, line) || other.line == line)&&(identical(other.action, action) || other.action == action)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.key, key) || other.key == key)&&(identical(other.reason, reason) || other.reason == reason)&&const DeepCollectionEquality().equals(other._notes, _notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,line,action,kind,key,reason,const DeepCollectionEquality().hash(_notes));

@override
String toString() {
  return 'RestoreReportOutcomes(line: $line, action: $action, kind: $kind, key: $key, reason: $reason, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$RestoreReportOutcomesCopyWith<$Res> implements $RestoreReportOutcomesCopyWith<$Res> {
  factory _$RestoreReportOutcomesCopyWith(_RestoreReportOutcomes value, $Res Function(_RestoreReportOutcomes) _then) = __$RestoreReportOutcomesCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'line') int line,@JsonKey(name: 'action') String action,@JsonKey(name: 'kind') String? kind,@JsonKey(name: 'key') String? key,@JsonKey(name: 'reason') String? reason,@JsonKey(name: 'notes') List<String>? notes
});




}
/// @nodoc
class __$RestoreReportOutcomesCopyWithImpl<$Res>
    implements _$RestoreReportOutcomesCopyWith<$Res> {
  __$RestoreReportOutcomesCopyWithImpl(this._self, this._then);

  final _RestoreReportOutcomes _self;
  final $Res Function(_RestoreReportOutcomes) _then;

/// Create a copy of RestoreReportOutcomes
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? line = null,Object? action = null,Object? kind = freezed,Object? key = freezed,Object? reason = freezed,Object? notes = freezed,}) {
  return _then(_RestoreReportOutcomes(
line: null == line ? _self.line : line // ignore: cast_nullable_to_non_nullable
as int,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self._notes : notes // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}


}


/// @nodoc
mixin _$RestoreReportSummary {

@JsonKey(name: 'create') int get create;@JsonKey(name: 'replace') int get replace;@JsonKey(name: 'skip') int get skip;@JsonKey(name: 'corrupt') int get corrupt;@JsonKey(name: 'source_unavailable') int get sourceUnavailable;@JsonKey(name: 'missing_dependency') int get missingDependency;@JsonKey(name: 'rejected') int get rejected;@JsonKey(name: 'invalid') int get invalid;@JsonKey(name: 'failed') int get failed;
/// Create a copy of RestoreReportSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RestoreReportSummaryCopyWith<RestoreReportSummary> get copyWith => _$RestoreReportSummaryCopyWithImpl<RestoreReportSummary>(this as RestoreReportSummary, _$identity);

  /// Serializes this RestoreReportSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestoreReportSummary&&(identical(other.create, create) || other.create == create)&&(identical(other.replace, replace) || other.replace == replace)&&(identical(other.skip, skip) || other.skip == skip)&&(identical(other.corrupt, corrupt) || other.corrupt == corrupt)&&(identical(other.sourceUnavailable, sourceUnavailable) || other.sourceUnavailable == sourceUnavailable)&&(identical(other.missingDependency, missingDependency) || other.missingDependency == missingDependency)&&(identical(other.rejected, rejected) || other.rejected == rejected)&&(identical(other.invalid, invalid) || other.invalid == invalid)&&(identical(other.failed, failed) || other.failed == failed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,create,replace,skip,corrupt,sourceUnavailable,missingDependency,rejected,invalid,failed);

@override
String toString() {
  return 'RestoreReportSummary(create: $create, replace: $replace, skip: $skip, corrupt: $corrupt, sourceUnavailable: $sourceUnavailable, missingDependency: $missingDependency, rejected: $rejected, invalid: $invalid, failed: $failed)';
}


}

/// @nodoc
abstract mixin class $RestoreReportSummaryCopyWith<$Res>  {
  factory $RestoreReportSummaryCopyWith(RestoreReportSummary value, $Res Function(RestoreReportSummary) _then) = _$RestoreReportSummaryCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'create') int create,@JsonKey(name: 'replace') int replace,@JsonKey(name: 'skip') int skip,@JsonKey(name: 'corrupt') int corrupt,@JsonKey(name: 'source_unavailable') int sourceUnavailable,@JsonKey(name: 'missing_dependency') int missingDependency,@JsonKey(name: 'rejected') int rejected,@JsonKey(name: 'invalid') int invalid,@JsonKey(name: 'failed') int failed
});




}
/// @nodoc
class _$RestoreReportSummaryCopyWithImpl<$Res>
    implements $RestoreReportSummaryCopyWith<$Res> {
  _$RestoreReportSummaryCopyWithImpl(this._self, this._then);

  final RestoreReportSummary _self;
  final $Res Function(RestoreReportSummary) _then;

/// Create a copy of RestoreReportSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? create = null,Object? replace = null,Object? skip = null,Object? corrupt = null,Object? sourceUnavailable = null,Object? missingDependency = null,Object? rejected = null,Object? invalid = null,Object? failed = null,}) {
  return _then(_self.copyWith(
create: null == create ? _self.create : create // ignore: cast_nullable_to_non_nullable
as int,replace: null == replace ? _self.replace : replace // ignore: cast_nullable_to_non_nullable
as int,skip: null == skip ? _self.skip : skip // ignore: cast_nullable_to_non_nullable
as int,corrupt: null == corrupt ? _self.corrupt : corrupt // ignore: cast_nullable_to_non_nullable
as int,sourceUnavailable: null == sourceUnavailable ? _self.sourceUnavailable : sourceUnavailable // ignore: cast_nullable_to_non_nullable
as int,missingDependency: null == missingDependency ? _self.missingDependency : missingDependency // ignore: cast_nullable_to_non_nullable
as int,rejected: null == rejected ? _self.rejected : rejected // ignore: cast_nullable_to_non_nullable
as int,invalid: null == invalid ? _self.invalid : invalid // ignore: cast_nullable_to_non_nullable
as int,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RestoreReportSummary].
extension RestoreReportSummaryPatterns on RestoreReportSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RestoreReportSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RestoreReportSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RestoreReportSummary value)  $default,){
final _that = this;
switch (_that) {
case _RestoreReportSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RestoreReportSummary value)?  $default,){
final _that = this;
switch (_that) {
case _RestoreReportSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'create')  int create, @JsonKey(name: 'replace')  int replace, @JsonKey(name: 'skip')  int skip, @JsonKey(name: 'corrupt')  int corrupt, @JsonKey(name: 'source_unavailable')  int sourceUnavailable, @JsonKey(name: 'missing_dependency')  int missingDependency, @JsonKey(name: 'rejected')  int rejected, @JsonKey(name: 'invalid')  int invalid, @JsonKey(name: 'failed')  int failed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RestoreReportSummary() when $default != null:
return $default(_that.create,_that.replace,_that.skip,_that.corrupt,_that.sourceUnavailable,_that.missingDependency,_that.rejected,_that.invalid,_that.failed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'create')  int create, @JsonKey(name: 'replace')  int replace, @JsonKey(name: 'skip')  int skip, @JsonKey(name: 'corrupt')  int corrupt, @JsonKey(name: 'source_unavailable')  int sourceUnavailable, @JsonKey(name: 'missing_dependency')  int missingDependency, @JsonKey(name: 'rejected')  int rejected, @JsonKey(name: 'invalid')  int invalid, @JsonKey(name: 'failed')  int failed)  $default,) {final _that = this;
switch (_that) {
case _RestoreReportSummary():
return $default(_that.create,_that.replace,_that.skip,_that.corrupt,_that.sourceUnavailable,_that.missingDependency,_that.rejected,_that.invalid,_that.failed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'create')  int create, @JsonKey(name: 'replace')  int replace, @JsonKey(name: 'skip')  int skip, @JsonKey(name: 'corrupt')  int corrupt, @JsonKey(name: 'source_unavailable')  int sourceUnavailable, @JsonKey(name: 'missing_dependency')  int missingDependency, @JsonKey(name: 'rejected')  int rejected, @JsonKey(name: 'invalid')  int invalid, @JsonKey(name: 'failed')  int failed)?  $default,) {final _that = this;
switch (_that) {
case _RestoreReportSummary() when $default != null:
return $default(_that.create,_that.replace,_that.skip,_that.corrupt,_that.sourceUnavailable,_that.missingDependency,_that.rejected,_that.invalid,_that.failed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RestoreReportSummary implements RestoreReportSummary {
  const _RestoreReportSummary({@JsonKey(name: 'create') required this.create, @JsonKey(name: 'replace') required this.replace, @JsonKey(name: 'skip') required this.skip, @JsonKey(name: 'corrupt') required this.corrupt, @JsonKey(name: 'source_unavailable') required this.sourceUnavailable, @JsonKey(name: 'missing_dependency') required this.missingDependency, @JsonKey(name: 'rejected') required this.rejected, @JsonKey(name: 'invalid') required this.invalid, @JsonKey(name: 'failed') required this.failed});
  factory _RestoreReportSummary.fromJson(Map<String, dynamic> json) => _$RestoreReportSummaryFromJson(json);

@override@JsonKey(name: 'create') final  int create;
@override@JsonKey(name: 'replace') final  int replace;
@override@JsonKey(name: 'skip') final  int skip;
@override@JsonKey(name: 'corrupt') final  int corrupt;
@override@JsonKey(name: 'source_unavailable') final  int sourceUnavailable;
@override@JsonKey(name: 'missing_dependency') final  int missingDependency;
@override@JsonKey(name: 'rejected') final  int rejected;
@override@JsonKey(name: 'invalid') final  int invalid;
@override@JsonKey(name: 'failed') final  int failed;

/// Create a copy of RestoreReportSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RestoreReportSummaryCopyWith<_RestoreReportSummary> get copyWith => __$RestoreReportSummaryCopyWithImpl<_RestoreReportSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RestoreReportSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RestoreReportSummary&&(identical(other.create, create) || other.create == create)&&(identical(other.replace, replace) || other.replace == replace)&&(identical(other.skip, skip) || other.skip == skip)&&(identical(other.corrupt, corrupt) || other.corrupt == corrupt)&&(identical(other.sourceUnavailable, sourceUnavailable) || other.sourceUnavailable == sourceUnavailable)&&(identical(other.missingDependency, missingDependency) || other.missingDependency == missingDependency)&&(identical(other.rejected, rejected) || other.rejected == rejected)&&(identical(other.invalid, invalid) || other.invalid == invalid)&&(identical(other.failed, failed) || other.failed == failed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,create,replace,skip,corrupt,sourceUnavailable,missingDependency,rejected,invalid,failed);

@override
String toString() {
  return 'RestoreReportSummary(create: $create, replace: $replace, skip: $skip, corrupt: $corrupt, sourceUnavailable: $sourceUnavailable, missingDependency: $missingDependency, rejected: $rejected, invalid: $invalid, failed: $failed)';
}


}

/// @nodoc
abstract mixin class _$RestoreReportSummaryCopyWith<$Res> implements $RestoreReportSummaryCopyWith<$Res> {
  factory _$RestoreReportSummaryCopyWith(_RestoreReportSummary value, $Res Function(_RestoreReportSummary) _then) = __$RestoreReportSummaryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'create') int create,@JsonKey(name: 'replace') int replace,@JsonKey(name: 'skip') int skip,@JsonKey(name: 'corrupt') int corrupt,@JsonKey(name: 'source_unavailable') int sourceUnavailable,@JsonKey(name: 'missing_dependency') int missingDependency,@JsonKey(name: 'rejected') int rejected,@JsonKey(name: 'invalid') int invalid,@JsonKey(name: 'failed') int failed
});




}
/// @nodoc
class __$RestoreReportSummaryCopyWithImpl<$Res>
    implements _$RestoreReportSummaryCopyWith<$Res> {
  __$RestoreReportSummaryCopyWithImpl(this._self, this._then);

  final _RestoreReportSummary _self;
  final $Res Function(_RestoreReportSummary) _then;

/// Create a copy of RestoreReportSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? create = null,Object? replace = null,Object? skip = null,Object? corrupt = null,Object? sourceUnavailable = null,Object? missingDependency = null,Object? rejected = null,Object? invalid = null,Object? failed = null,}) {
  return _then(_RestoreReportSummary(
create: null == create ? _self.create : create // ignore: cast_nullable_to_non_nullable
as int,replace: null == replace ? _self.replace : replace // ignore: cast_nullable_to_non_nullable
as int,skip: null == skip ? _self.skip : skip // ignore: cast_nullable_to_non_nullable
as int,corrupt: null == corrupt ? _self.corrupt : corrupt // ignore: cast_nullable_to_non_nullable
as int,sourceUnavailable: null == sourceUnavailable ? _self.sourceUnavailable : sourceUnavailable // ignore: cast_nullable_to_non_nullable
as int,missingDependency: null == missingDependency ? _self.missingDependency : missingDependency // ignore: cast_nullable_to_non_nullable
as int,rejected: null == rejected ? _self.rejected : rejected // ignore: cast_nullable_to_non_nullable
as int,invalid: null == invalid ? _self.invalid : invalid // ignore: cast_nullable_to_non_nullable
as int,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$RestoreResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'url') String get url;@JsonKey(name: 'version') int get version;@JsonKey(name: 'unchanged') bool get unchanged;@JsonKey(name: 'size_bytes') int get sizeBytes;@JsonKey(name: 'sanitizer_v') String get sanitizerV;@JsonKey(name: 'modified') bool get modified;@JsonKey(name: 'stripped') List<String> get stripped;@JsonKey(name: 'will_not_render') List<String> get willNotRender;@JsonKey(name: 'script_profile') String get scriptProfile;@JsonKey(name: 'visibility') String get visibility;@JsonKey(name: 'tags') List<String> get tags;@JsonKey(name: 'restored_from') int get restoredFrom;@JsonKey(name: 'source_sha256') String? get sourceSha256;@JsonKey(name: 'published_version') int? get publishedVersion;@JsonKey(name: 'title') String? get title;@JsonKey(name: 'description') String? get description;@JsonKey(name: 'slug') String? get slug;
/// Create a copy of RestoreResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RestoreResponseCopyWith<RestoreResponse> get copyWith => _$RestoreResponseCopyWithImpl<RestoreResponse>(this as RestoreResponse, _$identity);

  /// Serializes this RestoreResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestoreResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.url, url) || other.url == url)&&(identical(other.version, version) || other.version == version)&&(identical(other.unchanged, unchanged) || other.unchanged == unchanged)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.sanitizerV, sanitizerV) || other.sanitizerV == sanitizerV)&&(identical(other.modified, modified) || other.modified == modified)&&const DeepCollectionEquality().equals(other.stripped, stripped)&&const DeepCollectionEquality().equals(other.willNotRender, willNotRender)&&(identical(other.scriptProfile, scriptProfile) || other.scriptProfile == scriptProfile)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&const DeepCollectionEquality().equals(other.tags, tags)&&(identical(other.restoredFrom, restoredFrom) || other.restoredFrom == restoredFrom)&&(identical(other.sourceSha256, sourceSha256) || other.sourceSha256 == sourceSha256)&&(identical(other.publishedVersion, publishedVersion) || other.publishedVersion == publishedVersion)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,url,version,unchanged,sizeBytes,sanitizerV,modified,const DeepCollectionEquality().hash(stripped),const DeepCollectionEquality().hash(willNotRender),scriptProfile,visibility,const DeepCollectionEquality().hash(tags),restoredFrom,sourceSha256,publishedVersion,title,description,slug);

@override
String toString() {
  return 'RestoreResponse(publicId: $publicId, url: $url, version: $version, unchanged: $unchanged, sizeBytes: $sizeBytes, sanitizerV: $sanitizerV, modified: $modified, stripped: $stripped, willNotRender: $willNotRender, scriptProfile: $scriptProfile, visibility: $visibility, tags: $tags, restoredFrom: $restoredFrom, sourceSha256: $sourceSha256, publishedVersion: $publishedVersion, title: $title, description: $description, slug: $slug)';
}


}

/// @nodoc
abstract mixin class $RestoreResponseCopyWith<$Res>  {
  factory $RestoreResponseCopyWith(RestoreResponse value, $Res Function(RestoreResponse) _then) = _$RestoreResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'url') String url,@JsonKey(name: 'version') int version,@JsonKey(name: 'unchanged') bool unchanged,@JsonKey(name: 'size_bytes') int sizeBytes,@JsonKey(name: 'sanitizer_v') String sanitizerV,@JsonKey(name: 'modified') bool modified,@JsonKey(name: 'stripped') List<String> stripped,@JsonKey(name: 'will_not_render') List<String> willNotRender,@JsonKey(name: 'script_profile') String scriptProfile,@JsonKey(name: 'visibility') String visibility,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'restored_from') int restoredFrom,@JsonKey(name: 'source_sha256') String? sourceSha256,@JsonKey(name: 'published_version') int? publishedVersion,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug
});




}
/// @nodoc
class _$RestoreResponseCopyWithImpl<$Res>
    implements $RestoreResponseCopyWith<$Res> {
  _$RestoreResponseCopyWithImpl(this._self, this._then);

  final RestoreResponse _self;
  final $Res Function(RestoreResponse) _then;

/// Create a copy of RestoreResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? url = null,Object? version = null,Object? unchanged = null,Object? sizeBytes = null,Object? sanitizerV = null,Object? modified = null,Object? stripped = null,Object? willNotRender = null,Object? scriptProfile = null,Object? visibility = null,Object? tags = null,Object? restoredFrom = null,Object? sourceSha256 = freezed,Object? publishedVersion = freezed,Object? title = freezed,Object? description = freezed,Object? slug = freezed,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,unchanged: null == unchanged ? _self.unchanged : unchanged // ignore: cast_nullable_to_non_nullable
as bool,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sanitizerV: null == sanitizerV ? _self.sanitizerV : sanitizerV // ignore: cast_nullable_to_non_nullable
as String,modified: null == modified ? _self.modified : modified // ignore: cast_nullable_to_non_nullable
as bool,stripped: null == stripped ? _self.stripped : stripped // ignore: cast_nullable_to_non_nullable
as List<String>,willNotRender: null == willNotRender ? _self.willNotRender : willNotRender // ignore: cast_nullable_to_non_nullable
as List<String>,scriptProfile: null == scriptProfile ? _self.scriptProfile : scriptProfile // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,restoredFrom: null == restoredFrom ? _self.restoredFrom : restoredFrom // ignore: cast_nullable_to_non_nullable
as int,sourceSha256: freezed == sourceSha256 ? _self.sourceSha256 : sourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,publishedVersion: freezed == publishedVersion ? _self.publishedVersion : publishedVersion // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RestoreResponse].
extension RestoreResponsePatterns on RestoreResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RestoreResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RestoreResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RestoreResponse value)  $default,){
final _that = this;
switch (_that) {
case _RestoreResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RestoreResponse value)?  $default,){
final _that = this;
switch (_that) {
case _RestoreResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'url')  String url, @JsonKey(name: 'version')  int version, @JsonKey(name: 'unchanged')  bool unchanged, @JsonKey(name: 'size_bytes')  int sizeBytes, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'modified')  bool modified, @JsonKey(name: 'stripped')  List<String> stripped, @JsonKey(name: 'will_not_render')  List<String> willNotRender, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'restored_from')  int restoredFrom, @JsonKey(name: 'source_sha256')  String? sourceSha256, @JsonKey(name: 'published_version')  int? publishedVersion, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RestoreResponse() when $default != null:
return $default(_that.publicId,_that.url,_that.version,_that.unchanged,_that.sizeBytes,_that.sanitizerV,_that.modified,_that.stripped,_that.willNotRender,_that.scriptProfile,_that.visibility,_that.tags,_that.restoredFrom,_that.sourceSha256,_that.publishedVersion,_that.title,_that.description,_that.slug);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'url')  String url, @JsonKey(name: 'version')  int version, @JsonKey(name: 'unchanged')  bool unchanged, @JsonKey(name: 'size_bytes')  int sizeBytes, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'modified')  bool modified, @JsonKey(name: 'stripped')  List<String> stripped, @JsonKey(name: 'will_not_render')  List<String> willNotRender, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'restored_from')  int restoredFrom, @JsonKey(name: 'source_sha256')  String? sourceSha256, @JsonKey(name: 'published_version')  int? publishedVersion, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug)  $default,) {final _that = this;
switch (_that) {
case _RestoreResponse():
return $default(_that.publicId,_that.url,_that.version,_that.unchanged,_that.sizeBytes,_that.sanitizerV,_that.modified,_that.stripped,_that.willNotRender,_that.scriptProfile,_that.visibility,_that.tags,_that.restoredFrom,_that.sourceSha256,_that.publishedVersion,_that.title,_that.description,_that.slug);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'url')  String url, @JsonKey(name: 'version')  int version, @JsonKey(name: 'unchanged')  bool unchanged, @JsonKey(name: 'size_bytes')  int sizeBytes, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'modified')  bool modified, @JsonKey(name: 'stripped')  List<String> stripped, @JsonKey(name: 'will_not_render')  List<String> willNotRender, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'restored_from')  int restoredFrom, @JsonKey(name: 'source_sha256')  String? sourceSha256, @JsonKey(name: 'published_version')  int? publishedVersion, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug)?  $default,) {final _that = this;
switch (_that) {
case _RestoreResponse() when $default != null:
return $default(_that.publicId,_that.url,_that.version,_that.unchanged,_that.sizeBytes,_that.sanitizerV,_that.modified,_that.stripped,_that.willNotRender,_that.scriptProfile,_that.visibility,_that.tags,_that.restoredFrom,_that.sourceSha256,_that.publishedVersion,_that.title,_that.description,_that.slug);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RestoreResponse implements RestoreResponse {
  const _RestoreResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'url') required this.url, @JsonKey(name: 'version') required this.version, @JsonKey(name: 'unchanged') required this.unchanged, @JsonKey(name: 'size_bytes') required this.sizeBytes, @JsonKey(name: 'sanitizer_v') required this.sanitizerV, @JsonKey(name: 'modified') required this.modified, @JsonKey(name: 'stripped') required final  List<String> stripped, @JsonKey(name: 'will_not_render') required final  List<String> willNotRender, @JsonKey(name: 'script_profile') required this.scriptProfile, @JsonKey(name: 'visibility') required this.visibility, @JsonKey(name: 'tags') required final  List<String> tags, @JsonKey(name: 'restored_from') required this.restoredFrom, @JsonKey(name: 'source_sha256') this.sourceSha256, @JsonKey(name: 'published_version') this.publishedVersion, @JsonKey(name: 'title') this.title, @JsonKey(name: 'description') this.description, @JsonKey(name: 'slug') this.slug}): _stripped = stripped,_willNotRender = willNotRender,_tags = tags;
  factory _RestoreResponse.fromJson(Map<String, dynamic> json) => _$RestoreResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'url') final  String url;
@override@JsonKey(name: 'version') final  int version;
@override@JsonKey(name: 'unchanged') final  bool unchanged;
@override@JsonKey(name: 'size_bytes') final  int sizeBytes;
@override@JsonKey(name: 'sanitizer_v') final  String sanitizerV;
@override@JsonKey(name: 'modified') final  bool modified;
 final  List<String> _stripped;
@override@JsonKey(name: 'stripped') List<String> get stripped {
  if (_stripped is EqualUnmodifiableListView) return _stripped;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stripped);
}

 final  List<String> _willNotRender;
@override@JsonKey(name: 'will_not_render') List<String> get willNotRender {
  if (_willNotRender is EqualUnmodifiableListView) return _willNotRender;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_willNotRender);
}

@override@JsonKey(name: 'script_profile') final  String scriptProfile;
@override@JsonKey(name: 'visibility') final  String visibility;
 final  List<String> _tags;
@override@JsonKey(name: 'tags') List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey(name: 'restored_from') final  int restoredFrom;
@override@JsonKey(name: 'source_sha256') final  String? sourceSha256;
@override@JsonKey(name: 'published_version') final  int? publishedVersion;
@override@JsonKey(name: 'title') final  String? title;
@override@JsonKey(name: 'description') final  String? description;
@override@JsonKey(name: 'slug') final  String? slug;

/// Create a copy of RestoreResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RestoreResponseCopyWith<_RestoreResponse> get copyWith => __$RestoreResponseCopyWithImpl<_RestoreResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RestoreResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RestoreResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.url, url) || other.url == url)&&(identical(other.version, version) || other.version == version)&&(identical(other.unchanged, unchanged) || other.unchanged == unchanged)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.sanitizerV, sanitizerV) || other.sanitizerV == sanitizerV)&&(identical(other.modified, modified) || other.modified == modified)&&const DeepCollectionEquality().equals(other._stripped, _stripped)&&const DeepCollectionEquality().equals(other._willNotRender, _willNotRender)&&(identical(other.scriptProfile, scriptProfile) || other.scriptProfile == scriptProfile)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&const DeepCollectionEquality().equals(other._tags, _tags)&&(identical(other.restoredFrom, restoredFrom) || other.restoredFrom == restoredFrom)&&(identical(other.sourceSha256, sourceSha256) || other.sourceSha256 == sourceSha256)&&(identical(other.publishedVersion, publishedVersion) || other.publishedVersion == publishedVersion)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,url,version,unchanged,sizeBytes,sanitizerV,modified,const DeepCollectionEquality().hash(_stripped),const DeepCollectionEquality().hash(_willNotRender),scriptProfile,visibility,const DeepCollectionEquality().hash(_tags),restoredFrom,sourceSha256,publishedVersion,title,description,slug);

@override
String toString() {
  return 'RestoreResponse(publicId: $publicId, url: $url, version: $version, unchanged: $unchanged, sizeBytes: $sizeBytes, sanitizerV: $sanitizerV, modified: $modified, stripped: $stripped, willNotRender: $willNotRender, scriptProfile: $scriptProfile, visibility: $visibility, tags: $tags, restoredFrom: $restoredFrom, sourceSha256: $sourceSha256, publishedVersion: $publishedVersion, title: $title, description: $description, slug: $slug)';
}


}

/// @nodoc
abstract mixin class _$RestoreResponseCopyWith<$Res> implements $RestoreResponseCopyWith<$Res> {
  factory _$RestoreResponseCopyWith(_RestoreResponse value, $Res Function(_RestoreResponse) _then) = __$RestoreResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'url') String url,@JsonKey(name: 'version') int version,@JsonKey(name: 'unchanged') bool unchanged,@JsonKey(name: 'size_bytes') int sizeBytes,@JsonKey(name: 'sanitizer_v') String sanitizerV,@JsonKey(name: 'modified') bool modified,@JsonKey(name: 'stripped') List<String> stripped,@JsonKey(name: 'will_not_render') List<String> willNotRender,@JsonKey(name: 'script_profile') String scriptProfile,@JsonKey(name: 'visibility') String visibility,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'restored_from') int restoredFrom,@JsonKey(name: 'source_sha256') String? sourceSha256,@JsonKey(name: 'published_version') int? publishedVersion,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug
});




}
/// @nodoc
class __$RestoreResponseCopyWithImpl<$Res>
    implements _$RestoreResponseCopyWith<$Res> {
  __$RestoreResponseCopyWithImpl(this._self, this._then);

  final _RestoreResponse _self;
  final $Res Function(_RestoreResponse) _then;

/// Create a copy of RestoreResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? url = null,Object? version = null,Object? unchanged = null,Object? sizeBytes = null,Object? sanitizerV = null,Object? modified = null,Object? stripped = null,Object? willNotRender = null,Object? scriptProfile = null,Object? visibility = null,Object? tags = null,Object? restoredFrom = null,Object? sourceSha256 = freezed,Object? publishedVersion = freezed,Object? title = freezed,Object? description = freezed,Object? slug = freezed,}) {
  return _then(_RestoreResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,unchanged: null == unchanged ? _self.unchanged : unchanged // ignore: cast_nullable_to_non_nullable
as bool,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sanitizerV: null == sanitizerV ? _self.sanitizerV : sanitizerV // ignore: cast_nullable_to_non_nullable
as String,modified: null == modified ? _self.modified : modified // ignore: cast_nullable_to_non_nullable
as bool,stripped: null == stripped ? _self._stripped : stripped // ignore: cast_nullable_to_non_nullable
as List<String>,willNotRender: null == willNotRender ? _self._willNotRender : willNotRender // ignore: cast_nullable_to_non_nullable
as List<String>,scriptProfile: null == scriptProfile ? _self.scriptProfile : scriptProfile // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,restoredFrom: null == restoredFrom ? _self.restoredFrom : restoredFrom // ignore: cast_nullable_to_non_nullable
as int,sourceSha256: freezed == sourceSha256 ? _self.sourceSha256 : sourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,publishedVersion: freezed == publishedVersion ? _self.publishedVersion : publishedVersion // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RevokeAgentResponse {

@JsonKey(name: 'revoked') bool get revoked;@JsonKey(name: 'agent_id') String get agentId;@JsonKey(name: 'keys_revoked') int get keysRevoked;@JsonKey(name: 'oauth_clients_deleted') int get oauthClientsDeleted;
/// Create a copy of RevokeAgentResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RevokeAgentResponseCopyWith<RevokeAgentResponse> get copyWith => _$RevokeAgentResponseCopyWithImpl<RevokeAgentResponse>(this as RevokeAgentResponse, _$identity);

  /// Serializes this RevokeAgentResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RevokeAgentResponse&&(identical(other.revoked, revoked) || other.revoked == revoked)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.keysRevoked, keysRevoked) || other.keysRevoked == keysRevoked)&&(identical(other.oauthClientsDeleted, oauthClientsDeleted) || other.oauthClientsDeleted == oauthClientsDeleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,revoked,agentId,keysRevoked,oauthClientsDeleted);

@override
String toString() {
  return 'RevokeAgentResponse(revoked: $revoked, agentId: $agentId, keysRevoked: $keysRevoked, oauthClientsDeleted: $oauthClientsDeleted)';
}


}

/// @nodoc
abstract mixin class $RevokeAgentResponseCopyWith<$Res>  {
  factory $RevokeAgentResponseCopyWith(RevokeAgentResponse value, $Res Function(RevokeAgentResponse) _then) = _$RevokeAgentResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'revoked') bool revoked,@JsonKey(name: 'agent_id') String agentId,@JsonKey(name: 'keys_revoked') int keysRevoked,@JsonKey(name: 'oauth_clients_deleted') int oauthClientsDeleted
});




}
/// @nodoc
class _$RevokeAgentResponseCopyWithImpl<$Res>
    implements $RevokeAgentResponseCopyWith<$Res> {
  _$RevokeAgentResponseCopyWithImpl(this._self, this._then);

  final RevokeAgentResponse _self;
  final $Res Function(RevokeAgentResponse) _then;

/// Create a copy of RevokeAgentResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? revoked = null,Object? agentId = null,Object? keysRevoked = null,Object? oauthClientsDeleted = null,}) {
  return _then(_self.copyWith(
revoked: null == revoked ? _self.revoked : revoked // ignore: cast_nullable_to_non_nullable
as bool,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,keysRevoked: null == keysRevoked ? _self.keysRevoked : keysRevoked // ignore: cast_nullable_to_non_nullable
as int,oauthClientsDeleted: null == oauthClientsDeleted ? _self.oauthClientsDeleted : oauthClientsDeleted // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RevokeAgentResponse].
extension RevokeAgentResponsePatterns on RevokeAgentResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RevokeAgentResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RevokeAgentResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RevokeAgentResponse value)  $default,){
final _that = this;
switch (_that) {
case _RevokeAgentResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RevokeAgentResponse value)?  $default,){
final _that = this;
switch (_that) {
case _RevokeAgentResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'revoked')  bool revoked, @JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'keys_revoked')  int keysRevoked, @JsonKey(name: 'oauth_clients_deleted')  int oauthClientsDeleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RevokeAgentResponse() when $default != null:
return $default(_that.revoked,_that.agentId,_that.keysRevoked,_that.oauthClientsDeleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'revoked')  bool revoked, @JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'keys_revoked')  int keysRevoked, @JsonKey(name: 'oauth_clients_deleted')  int oauthClientsDeleted)  $default,) {final _that = this;
switch (_that) {
case _RevokeAgentResponse():
return $default(_that.revoked,_that.agentId,_that.keysRevoked,_that.oauthClientsDeleted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'revoked')  bool revoked, @JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'keys_revoked')  int keysRevoked, @JsonKey(name: 'oauth_clients_deleted')  int oauthClientsDeleted)?  $default,) {final _that = this;
switch (_that) {
case _RevokeAgentResponse() when $default != null:
return $default(_that.revoked,_that.agentId,_that.keysRevoked,_that.oauthClientsDeleted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RevokeAgentResponse implements RevokeAgentResponse {
  const _RevokeAgentResponse({@JsonKey(name: 'revoked') required this.revoked, @JsonKey(name: 'agent_id') required this.agentId, @JsonKey(name: 'keys_revoked') required this.keysRevoked, @JsonKey(name: 'oauth_clients_deleted') required this.oauthClientsDeleted});
  factory _RevokeAgentResponse.fromJson(Map<String, dynamic> json) => _$RevokeAgentResponseFromJson(json);

@override@JsonKey(name: 'revoked') final  bool revoked;
@override@JsonKey(name: 'agent_id') final  String agentId;
@override@JsonKey(name: 'keys_revoked') final  int keysRevoked;
@override@JsonKey(name: 'oauth_clients_deleted') final  int oauthClientsDeleted;

/// Create a copy of RevokeAgentResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RevokeAgentResponseCopyWith<_RevokeAgentResponse> get copyWith => __$RevokeAgentResponseCopyWithImpl<_RevokeAgentResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RevokeAgentResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RevokeAgentResponse&&(identical(other.revoked, revoked) || other.revoked == revoked)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.keysRevoked, keysRevoked) || other.keysRevoked == keysRevoked)&&(identical(other.oauthClientsDeleted, oauthClientsDeleted) || other.oauthClientsDeleted == oauthClientsDeleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,revoked,agentId,keysRevoked,oauthClientsDeleted);

@override
String toString() {
  return 'RevokeAgentResponse(revoked: $revoked, agentId: $agentId, keysRevoked: $keysRevoked, oauthClientsDeleted: $oauthClientsDeleted)';
}


}

/// @nodoc
abstract mixin class _$RevokeAgentResponseCopyWith<$Res> implements $RevokeAgentResponseCopyWith<$Res> {
  factory _$RevokeAgentResponseCopyWith(_RevokeAgentResponse value, $Res Function(_RevokeAgentResponse) _then) = __$RevokeAgentResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'revoked') bool revoked,@JsonKey(name: 'agent_id') String agentId,@JsonKey(name: 'keys_revoked') int keysRevoked,@JsonKey(name: 'oauth_clients_deleted') int oauthClientsDeleted
});




}
/// @nodoc
class __$RevokeAgentResponseCopyWithImpl<$Res>
    implements _$RevokeAgentResponseCopyWith<$Res> {
  __$RevokeAgentResponseCopyWithImpl(this._self, this._then);

  final _RevokeAgentResponse _self;
  final $Res Function(_RevokeAgentResponse) _then;

/// Create a copy of RevokeAgentResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? revoked = null,Object? agentId = null,Object? keysRevoked = null,Object? oauthClientsDeleted = null,}) {
  return _then(_RevokeAgentResponse(
revoked: null == revoked ? _self.revoked : revoked // ignore: cast_nullable_to_non_nullable
as bool,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,keysRevoked: null == keysRevoked ? _self.keysRevoked : keysRevoked // ignore: cast_nullable_to_non_nullable
as int,oauthClientsDeleted: null == oauthClientsDeleted ? _self.oauthClientsDeleted : oauthClientsDeleted // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$RevokeKeyResponse {

@JsonKey(name: 'revoked') bool get revoked;@JsonKey(name: 'key_id') String get keyId;@JsonKey(name: 'agent_id') String get agentId;@JsonKey(name: 'key_prefix') String get keyPrefix;
/// Create a copy of RevokeKeyResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RevokeKeyResponseCopyWith<RevokeKeyResponse> get copyWith => _$RevokeKeyResponseCopyWithImpl<RevokeKeyResponse>(this as RevokeKeyResponse, _$identity);

  /// Serializes this RevokeKeyResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RevokeKeyResponse&&(identical(other.revoked, revoked) || other.revoked == revoked)&&(identical(other.keyId, keyId) || other.keyId == keyId)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.keyPrefix, keyPrefix) || other.keyPrefix == keyPrefix));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,revoked,keyId,agentId,keyPrefix);

@override
String toString() {
  return 'RevokeKeyResponse(revoked: $revoked, keyId: $keyId, agentId: $agentId, keyPrefix: $keyPrefix)';
}


}

/// @nodoc
abstract mixin class $RevokeKeyResponseCopyWith<$Res>  {
  factory $RevokeKeyResponseCopyWith(RevokeKeyResponse value, $Res Function(RevokeKeyResponse) _then) = _$RevokeKeyResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'revoked') bool revoked,@JsonKey(name: 'key_id') String keyId,@JsonKey(name: 'agent_id') String agentId,@JsonKey(name: 'key_prefix') String keyPrefix
});




}
/// @nodoc
class _$RevokeKeyResponseCopyWithImpl<$Res>
    implements $RevokeKeyResponseCopyWith<$Res> {
  _$RevokeKeyResponseCopyWithImpl(this._self, this._then);

  final RevokeKeyResponse _self;
  final $Res Function(RevokeKeyResponse) _then;

/// Create a copy of RevokeKeyResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? revoked = null,Object? keyId = null,Object? agentId = null,Object? keyPrefix = null,}) {
  return _then(_self.copyWith(
revoked: null == revoked ? _self.revoked : revoked // ignore: cast_nullable_to_non_nullable
as bool,keyId: null == keyId ? _self.keyId : keyId // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,keyPrefix: null == keyPrefix ? _self.keyPrefix : keyPrefix // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RevokeKeyResponse].
extension RevokeKeyResponsePatterns on RevokeKeyResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RevokeKeyResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RevokeKeyResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RevokeKeyResponse value)  $default,){
final _that = this;
switch (_that) {
case _RevokeKeyResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RevokeKeyResponse value)?  $default,){
final _that = this;
switch (_that) {
case _RevokeKeyResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'revoked')  bool revoked, @JsonKey(name: 'key_id')  String keyId, @JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'key_prefix')  String keyPrefix)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RevokeKeyResponse() when $default != null:
return $default(_that.revoked,_that.keyId,_that.agentId,_that.keyPrefix);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'revoked')  bool revoked, @JsonKey(name: 'key_id')  String keyId, @JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'key_prefix')  String keyPrefix)  $default,) {final _that = this;
switch (_that) {
case _RevokeKeyResponse():
return $default(_that.revoked,_that.keyId,_that.agentId,_that.keyPrefix);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'revoked')  bool revoked, @JsonKey(name: 'key_id')  String keyId, @JsonKey(name: 'agent_id')  String agentId, @JsonKey(name: 'key_prefix')  String keyPrefix)?  $default,) {final _that = this;
switch (_that) {
case _RevokeKeyResponse() when $default != null:
return $default(_that.revoked,_that.keyId,_that.agentId,_that.keyPrefix);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RevokeKeyResponse implements RevokeKeyResponse {
  const _RevokeKeyResponse({@JsonKey(name: 'revoked') required this.revoked, @JsonKey(name: 'key_id') required this.keyId, @JsonKey(name: 'agent_id') required this.agentId, @JsonKey(name: 'key_prefix') required this.keyPrefix});
  factory _RevokeKeyResponse.fromJson(Map<String, dynamic> json) => _$RevokeKeyResponseFromJson(json);

@override@JsonKey(name: 'revoked') final  bool revoked;
@override@JsonKey(name: 'key_id') final  String keyId;
@override@JsonKey(name: 'agent_id') final  String agentId;
@override@JsonKey(name: 'key_prefix') final  String keyPrefix;

/// Create a copy of RevokeKeyResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RevokeKeyResponseCopyWith<_RevokeKeyResponse> get copyWith => __$RevokeKeyResponseCopyWithImpl<_RevokeKeyResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RevokeKeyResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RevokeKeyResponse&&(identical(other.revoked, revoked) || other.revoked == revoked)&&(identical(other.keyId, keyId) || other.keyId == keyId)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.keyPrefix, keyPrefix) || other.keyPrefix == keyPrefix));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,revoked,keyId,agentId,keyPrefix);

@override
String toString() {
  return 'RevokeKeyResponse(revoked: $revoked, keyId: $keyId, agentId: $agentId, keyPrefix: $keyPrefix)';
}


}

/// @nodoc
abstract mixin class _$RevokeKeyResponseCopyWith<$Res> implements $RevokeKeyResponseCopyWith<$Res> {
  factory _$RevokeKeyResponseCopyWith(_RevokeKeyResponse value, $Res Function(_RevokeKeyResponse) _then) = __$RevokeKeyResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'revoked') bool revoked,@JsonKey(name: 'key_id') String keyId,@JsonKey(name: 'agent_id') String agentId,@JsonKey(name: 'key_prefix') String keyPrefix
});




}
/// @nodoc
class __$RevokeKeyResponseCopyWithImpl<$Res>
    implements _$RevokeKeyResponseCopyWith<$Res> {
  __$RevokeKeyResponseCopyWithImpl(this._self, this._then);

  final _RevokeKeyResponse _self;
  final $Res Function(_RevokeKeyResponse) _then;

/// Create a copy of RevokeKeyResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? revoked = null,Object? keyId = null,Object? agentId = null,Object? keyPrefix = null,}) {
  return _then(_RevokeKeyResponse(
revoked: null == revoked ? _self.revoked : revoked // ignore: cast_nullable_to_non_nullable
as bool,keyId: null == keyId ? _self.keyId : keyId // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,keyPrefix: null == keyPrefix ? _self.keyPrefix : keyPrefix // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$RevokeResponse {

@JsonKey(name: 'revoked') bool get revoked;@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'r2_objects_purged') int get r2ObjectsPurged;
/// Create a copy of RevokeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RevokeResponseCopyWith<RevokeResponse> get copyWith => _$RevokeResponseCopyWithImpl<RevokeResponse>(this as RevokeResponse, _$identity);

  /// Serializes this RevokeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RevokeResponse&&(identical(other.revoked, revoked) || other.revoked == revoked)&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.r2ObjectsPurged, r2ObjectsPurged) || other.r2ObjectsPurged == r2ObjectsPurged));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,revoked,publicId,r2ObjectsPurged);

@override
String toString() {
  return 'RevokeResponse(revoked: $revoked, publicId: $publicId, r2ObjectsPurged: $r2ObjectsPurged)';
}


}

/// @nodoc
abstract mixin class $RevokeResponseCopyWith<$Res>  {
  factory $RevokeResponseCopyWith(RevokeResponse value, $Res Function(RevokeResponse) _then) = _$RevokeResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'revoked') bool revoked,@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'r2_objects_purged') int r2ObjectsPurged
});




}
/// @nodoc
class _$RevokeResponseCopyWithImpl<$Res>
    implements $RevokeResponseCopyWith<$Res> {
  _$RevokeResponseCopyWithImpl(this._self, this._then);

  final RevokeResponse _self;
  final $Res Function(RevokeResponse) _then;

/// Create a copy of RevokeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? revoked = null,Object? publicId = null,Object? r2ObjectsPurged = null,}) {
  return _then(_self.copyWith(
revoked: null == revoked ? _self.revoked : revoked // ignore: cast_nullable_to_non_nullable
as bool,publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,r2ObjectsPurged: null == r2ObjectsPurged ? _self.r2ObjectsPurged : r2ObjectsPurged // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RevokeResponse].
extension RevokeResponsePatterns on RevokeResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RevokeResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RevokeResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RevokeResponse value)  $default,){
final _that = this;
switch (_that) {
case _RevokeResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RevokeResponse value)?  $default,){
final _that = this;
switch (_that) {
case _RevokeResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'revoked')  bool revoked, @JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'r2_objects_purged')  int r2ObjectsPurged)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RevokeResponse() when $default != null:
return $default(_that.revoked,_that.publicId,_that.r2ObjectsPurged);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'revoked')  bool revoked, @JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'r2_objects_purged')  int r2ObjectsPurged)  $default,) {final _that = this;
switch (_that) {
case _RevokeResponse():
return $default(_that.revoked,_that.publicId,_that.r2ObjectsPurged);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'revoked')  bool revoked, @JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'r2_objects_purged')  int r2ObjectsPurged)?  $default,) {final _that = this;
switch (_that) {
case _RevokeResponse() when $default != null:
return $default(_that.revoked,_that.publicId,_that.r2ObjectsPurged);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RevokeResponse implements RevokeResponse {
  const _RevokeResponse({@JsonKey(name: 'revoked') required this.revoked, @JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'r2_objects_purged') required this.r2ObjectsPurged});
  factory _RevokeResponse.fromJson(Map<String, dynamic> json) => _$RevokeResponseFromJson(json);

@override@JsonKey(name: 'revoked') final  bool revoked;
@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'r2_objects_purged') final  int r2ObjectsPurged;

/// Create a copy of RevokeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RevokeResponseCopyWith<_RevokeResponse> get copyWith => __$RevokeResponseCopyWithImpl<_RevokeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RevokeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RevokeResponse&&(identical(other.revoked, revoked) || other.revoked == revoked)&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.r2ObjectsPurged, r2ObjectsPurged) || other.r2ObjectsPurged == r2ObjectsPurged));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,revoked,publicId,r2ObjectsPurged);

@override
String toString() {
  return 'RevokeResponse(revoked: $revoked, publicId: $publicId, r2ObjectsPurged: $r2ObjectsPurged)';
}


}

/// @nodoc
abstract mixin class _$RevokeResponseCopyWith<$Res> implements $RevokeResponseCopyWith<$Res> {
  factory _$RevokeResponseCopyWith(_RevokeResponse value, $Res Function(_RevokeResponse) _then) = __$RevokeResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'revoked') bool revoked,@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'r2_objects_purged') int r2ObjectsPurged
});




}
/// @nodoc
class __$RevokeResponseCopyWithImpl<$Res>
    implements _$RevokeResponseCopyWith<$Res> {
  __$RevokeResponseCopyWithImpl(this._self, this._then);

  final _RevokeResponse _self;
  final $Res Function(_RevokeResponse) _then;

/// Create a copy of RevokeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? revoked = null,Object? publicId = null,Object? r2ObjectsPurged = null,}) {
  return _then(_RevokeResponse(
revoked: null == revoked ? _self.revoked : revoked // ignore: cast_nullable_to_non_nullable
as bool,publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,r2ObjectsPurged: null == r2ObjectsPurged ? _self.r2ObjectsPurged : r2ObjectsPurged // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SearchDocumentsResponse {

@JsonKey(name: 'documents') List<SearchHit> get documents;
/// Create a copy of SearchDocumentsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchDocumentsResponseCopyWith<SearchDocumentsResponse> get copyWith => _$SearchDocumentsResponseCopyWithImpl<SearchDocumentsResponse>(this as SearchDocumentsResponse, _$identity);

  /// Serializes this SearchDocumentsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchDocumentsResponse&&const DeepCollectionEquality().equals(other.documents, documents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(documents));

@override
String toString() {
  return 'SearchDocumentsResponse(documents: $documents)';
}


}

/// @nodoc
abstract mixin class $SearchDocumentsResponseCopyWith<$Res>  {
  factory $SearchDocumentsResponseCopyWith(SearchDocumentsResponse value, $Res Function(SearchDocumentsResponse) _then) = _$SearchDocumentsResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'documents') List<SearchHit> documents
});




}
/// @nodoc
class _$SearchDocumentsResponseCopyWithImpl<$Res>
    implements $SearchDocumentsResponseCopyWith<$Res> {
  _$SearchDocumentsResponseCopyWithImpl(this._self, this._then);

  final SearchDocumentsResponse _self;
  final $Res Function(SearchDocumentsResponse) _then;

/// Create a copy of SearchDocumentsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? documents = null,}) {
  return _then(_self.copyWith(
documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as List<SearchHit>,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchDocumentsResponse].
extension SearchDocumentsResponsePatterns on SearchDocumentsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchDocumentsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchDocumentsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchDocumentsResponse value)  $default,){
final _that = this;
switch (_that) {
case _SearchDocumentsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchDocumentsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SearchDocumentsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'documents')  List<SearchHit> documents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchDocumentsResponse() when $default != null:
return $default(_that.documents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'documents')  List<SearchHit> documents)  $default,) {final _that = this;
switch (_that) {
case _SearchDocumentsResponse():
return $default(_that.documents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'documents')  List<SearchHit> documents)?  $default,) {final _that = this;
switch (_that) {
case _SearchDocumentsResponse() when $default != null:
return $default(_that.documents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SearchDocumentsResponse implements SearchDocumentsResponse {
  const _SearchDocumentsResponse({@JsonKey(name: 'documents') required final  List<SearchHit> documents}): _documents = documents;
  factory _SearchDocumentsResponse.fromJson(Map<String, dynamic> json) => _$SearchDocumentsResponseFromJson(json);

 final  List<SearchHit> _documents;
@override@JsonKey(name: 'documents') List<SearchHit> get documents {
  if (_documents is EqualUnmodifiableListView) return _documents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documents);
}


/// Create a copy of SearchDocumentsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchDocumentsResponseCopyWith<_SearchDocumentsResponse> get copyWith => __$SearchDocumentsResponseCopyWithImpl<_SearchDocumentsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SearchDocumentsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchDocumentsResponse&&const DeepCollectionEquality().equals(other._documents, _documents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_documents));

@override
String toString() {
  return 'SearchDocumentsResponse(documents: $documents)';
}


}

/// @nodoc
abstract mixin class _$SearchDocumentsResponseCopyWith<$Res> implements $SearchDocumentsResponseCopyWith<$Res> {
  factory _$SearchDocumentsResponseCopyWith(_SearchDocumentsResponse value, $Res Function(_SearchDocumentsResponse) _then) = __$SearchDocumentsResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'documents') List<SearchHit> documents
});




}
/// @nodoc
class __$SearchDocumentsResponseCopyWithImpl<$Res>
    implements _$SearchDocumentsResponseCopyWith<$Res> {
  __$SearchDocumentsResponseCopyWithImpl(this._self, this._then);

  final _SearchDocumentsResponse _self;
  final $Res Function(_SearchDocumentsResponse) _then;

/// Create a copy of SearchDocumentsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? documents = null,}) {
  return _then(_SearchDocumentsResponse(
documents: null == documents ? _self._documents : documents // ignore: cast_nullable_to_non_nullable
as List<SearchHit>,
  ));
}


}


/// @nodoc
mixin _$SearchHit {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt;@JsonKey(name: 'created_by_kind') String get createdByKind;@JsonKey(name: 'open_notes_for_agent') int get openNotesForAgent;@JsonKey(name: 'open_notes_for_operator') int get openNotesForOperator;@JsonKey(name: 'tags') List<String> get tags;@JsonKey(name: 'status') String get status;@JsonKey(name: 'visibility') String get visibility;@JsonKey(name: 'score') double get score;@JsonKey(name: 'matched_field') String get matchedField;@JsonKey(name: 'snippet') String get snippet;@JsonKey(name: 'current_ver') int? get currentVer;@JsonKey(name: 'current_version_at') DateTime? get currentVersionAt;@JsonKey(name: 'created_by_id') String? get createdById;@JsonKey(name: 'created_by_name') String? get createdByName;@JsonKey(name: 'current_author_kind') String? get currentAuthorKind;@JsonKey(name: 'current_author_id') String? get currentAuthorId;@JsonKey(name: 'current_author_name') String? get currentAuthorName;@JsonKey(name: 'current_author_client_id') String? get currentAuthorClientId;@JsonKey(name: 'current_size') int? get currentSize;@JsonKey(name: 'current_source_sha256') String? get currentSourceSha256;@JsonKey(name: 'published_ver') int? get publishedVer;@JsonKey(name: 'published_source_sha256') String? get publishedSourceSha256;@JsonKey(name: 'current_script_profile') String? get currentScriptProfile;@JsonKey(name: 'published_script_profile') String? get publishedScriptProfile;@JsonKey(name: 'last_note_at') DateTime? get lastNoteAt;@JsonKey(name: 'revoked_at') DateTime? get revokedAt;@JsonKey(name: 'title') String? get title;@JsonKey(name: 'description') String? get description;@JsonKey(name: 'slug') String? get slug;@JsonKey(name: 'superseded_by') String? get supersededBy;
/// Create a copy of SearchHit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchHitCopyWith<SearchHit> get copyWith => _$SearchHitCopyWithImpl<SearchHit>(this as SearchHit, _$identity);

  /// Serializes this SearchHit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchHit&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.createdByKind, createdByKind) || other.createdByKind == createdByKind)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&const DeepCollectionEquality().equals(other.tags, tags)&&(identical(other.status, status) || other.status == status)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.score, score) || other.score == score)&&(identical(other.matchedField, matchedField) || other.matchedField == matchedField)&&(identical(other.snippet, snippet) || other.snippet == snippet)&&(identical(other.currentVer, currentVer) || other.currentVer == currentVer)&&(identical(other.currentVersionAt, currentVersionAt) || other.currentVersionAt == currentVersionAt)&&(identical(other.createdById, createdById) || other.createdById == createdById)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.currentAuthorKind, currentAuthorKind) || other.currentAuthorKind == currentAuthorKind)&&(identical(other.currentAuthorId, currentAuthorId) || other.currentAuthorId == currentAuthorId)&&(identical(other.currentAuthorName, currentAuthorName) || other.currentAuthorName == currentAuthorName)&&(identical(other.currentAuthorClientId, currentAuthorClientId) || other.currentAuthorClientId == currentAuthorClientId)&&(identical(other.currentSize, currentSize) || other.currentSize == currentSize)&&(identical(other.currentSourceSha256, currentSourceSha256) || other.currentSourceSha256 == currentSourceSha256)&&(identical(other.publishedVer, publishedVer) || other.publishedVer == publishedVer)&&(identical(other.publishedSourceSha256, publishedSourceSha256) || other.publishedSourceSha256 == publishedSourceSha256)&&(identical(other.currentScriptProfile, currentScriptProfile) || other.currentScriptProfile == currentScriptProfile)&&(identical(other.publishedScriptProfile, publishedScriptProfile) || other.publishedScriptProfile == publishedScriptProfile)&&(identical(other.lastNoteAt, lastNoteAt) || other.lastNoteAt == lastNoteAt)&&(identical(other.revokedAt, revokedAt) || other.revokedAt == revokedAt)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,publicId,createdAt,updatedAt,createdByKind,openNotesForAgent,openNotesForOperator,const DeepCollectionEquality().hash(tags),status,visibility,score,matchedField,snippet,currentVer,currentVersionAt,createdById,createdByName,currentAuthorKind,currentAuthorId,currentAuthorName,currentAuthorClientId,currentSize,currentSourceSha256,publishedVer,publishedSourceSha256,currentScriptProfile,publishedScriptProfile,lastNoteAt,revokedAt,title,description,slug,supersededBy]);

@override
String toString() {
  return 'SearchHit(publicId: $publicId, createdAt: $createdAt, updatedAt: $updatedAt, createdByKind: $createdByKind, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, tags: $tags, status: $status, visibility: $visibility, score: $score, matchedField: $matchedField, snippet: $snippet, currentVer: $currentVer, currentVersionAt: $currentVersionAt, createdById: $createdById, createdByName: $createdByName, currentAuthorKind: $currentAuthorKind, currentAuthorId: $currentAuthorId, currentAuthorName: $currentAuthorName, currentAuthorClientId: $currentAuthorClientId, currentSize: $currentSize, currentSourceSha256: $currentSourceSha256, publishedVer: $publishedVer, publishedSourceSha256: $publishedSourceSha256, currentScriptProfile: $currentScriptProfile, publishedScriptProfile: $publishedScriptProfile, lastNoteAt: $lastNoteAt, revokedAt: $revokedAt, title: $title, description: $description, slug: $slug, supersededBy: $supersededBy)';
}


}

/// @nodoc
abstract mixin class $SearchHitCopyWith<$Res>  {
  factory $SearchHitCopyWith(SearchHit value, $Res Function(SearchHit) _then) = _$SearchHitCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'created_by_kind') String createdByKind,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'status') String status,@JsonKey(name: 'visibility') String visibility,@JsonKey(name: 'score') double score,@JsonKey(name: 'matched_field') String matchedField,@JsonKey(name: 'snippet') String snippet,@JsonKey(name: 'current_ver') int? currentVer,@JsonKey(name: 'current_version_at') DateTime? currentVersionAt,@JsonKey(name: 'created_by_id') String? createdById,@JsonKey(name: 'created_by_name') String? createdByName,@JsonKey(name: 'current_author_kind') String? currentAuthorKind,@JsonKey(name: 'current_author_id') String? currentAuthorId,@JsonKey(name: 'current_author_name') String? currentAuthorName,@JsonKey(name: 'current_author_client_id') String? currentAuthorClientId,@JsonKey(name: 'current_size') int? currentSize,@JsonKey(name: 'current_source_sha256') String? currentSourceSha256,@JsonKey(name: 'published_ver') int? publishedVer,@JsonKey(name: 'published_source_sha256') String? publishedSourceSha256,@JsonKey(name: 'current_script_profile') String? currentScriptProfile,@JsonKey(name: 'published_script_profile') String? publishedScriptProfile,@JsonKey(name: 'last_note_at') DateTime? lastNoteAt,@JsonKey(name: 'revoked_at') DateTime? revokedAt,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'superseded_by') String? supersededBy
});




}
/// @nodoc
class _$SearchHitCopyWithImpl<$Res>
    implements $SearchHitCopyWith<$Res> {
  _$SearchHitCopyWithImpl(this._self, this._then);

  final SearchHit _self;
  final $Res Function(SearchHit) _then;

/// Create a copy of SearchHit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? createdAt = null,Object? updatedAt = null,Object? createdByKind = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? tags = null,Object? status = null,Object? visibility = null,Object? score = null,Object? matchedField = null,Object? snippet = null,Object? currentVer = freezed,Object? currentVersionAt = freezed,Object? createdById = freezed,Object? createdByName = freezed,Object? currentAuthorKind = freezed,Object? currentAuthorId = freezed,Object? currentAuthorName = freezed,Object? currentAuthorClientId = freezed,Object? currentSize = freezed,Object? currentSourceSha256 = freezed,Object? publishedVer = freezed,Object? publishedSourceSha256 = freezed,Object? currentScriptProfile = freezed,Object? publishedScriptProfile = freezed,Object? lastNoteAt = freezed,Object? revokedAt = freezed,Object? title = freezed,Object? description = freezed,Object? slug = freezed,Object? supersededBy = freezed,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByKind: null == createdByKind ? _self.createdByKind : createdByKind // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,matchedField: null == matchedField ? _self.matchedField : matchedField // ignore: cast_nullable_to_non_nullable
as String,snippet: null == snippet ? _self.snippet : snippet // ignore: cast_nullable_to_non_nullable
as String,currentVer: freezed == currentVer ? _self.currentVer : currentVer // ignore: cast_nullable_to_non_nullable
as int?,currentVersionAt: freezed == currentVersionAt ? _self.currentVersionAt : currentVersionAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdById: freezed == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String?,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorKind: freezed == currentAuthorKind ? _self.currentAuthorKind : currentAuthorKind // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorId: freezed == currentAuthorId ? _self.currentAuthorId : currentAuthorId // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorName: freezed == currentAuthorName ? _self.currentAuthorName : currentAuthorName // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorClientId: freezed == currentAuthorClientId ? _self.currentAuthorClientId : currentAuthorClientId // ignore: cast_nullable_to_non_nullable
as String?,currentSize: freezed == currentSize ? _self.currentSize : currentSize // ignore: cast_nullable_to_non_nullable
as int?,currentSourceSha256: freezed == currentSourceSha256 ? _self.currentSourceSha256 : currentSourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,publishedVer: freezed == publishedVer ? _self.publishedVer : publishedVer // ignore: cast_nullable_to_non_nullable
as int?,publishedSourceSha256: freezed == publishedSourceSha256 ? _self.publishedSourceSha256 : publishedSourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,currentScriptProfile: freezed == currentScriptProfile ? _self.currentScriptProfile : currentScriptProfile // ignore: cast_nullable_to_non_nullable
as String?,publishedScriptProfile: freezed == publishedScriptProfile ? _self.publishedScriptProfile : publishedScriptProfile // ignore: cast_nullable_to_non_nullable
as String?,lastNoteAt: freezed == lastNoteAt ? _self.lastNoteAt : lastNoteAt // ignore: cast_nullable_to_non_nullable
as DateTime?,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchHit].
extension SearchHitPatterns on SearchHit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchHit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchHit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchHit value)  $default,){
final _that = this;
switch (_that) {
case _SearchHit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchHit value)?  $default,){
final _that = this;
switch (_that) {
case _SearchHit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'created_by_kind')  String createdByKind, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'score')  double score, @JsonKey(name: 'matched_field')  String matchedField, @JsonKey(name: 'snippet')  String snippet, @JsonKey(name: 'current_ver')  int? currentVer, @JsonKey(name: 'current_version_at')  DateTime? currentVersionAt, @JsonKey(name: 'created_by_id')  String? createdById, @JsonKey(name: 'created_by_name')  String? createdByName, @JsonKey(name: 'current_author_kind')  String? currentAuthorKind, @JsonKey(name: 'current_author_id')  String? currentAuthorId, @JsonKey(name: 'current_author_name')  String? currentAuthorName, @JsonKey(name: 'current_author_client_id')  String? currentAuthorClientId, @JsonKey(name: 'current_size')  int? currentSize, @JsonKey(name: 'current_source_sha256')  String? currentSourceSha256, @JsonKey(name: 'published_ver')  int? publishedVer, @JsonKey(name: 'published_source_sha256')  String? publishedSourceSha256, @JsonKey(name: 'current_script_profile')  String? currentScriptProfile, @JsonKey(name: 'published_script_profile')  String? publishedScriptProfile, @JsonKey(name: 'last_note_at')  DateTime? lastNoteAt, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchHit() when $default != null:
return $default(_that.publicId,_that.createdAt,_that.updatedAt,_that.createdByKind,_that.openNotesForAgent,_that.openNotesForOperator,_that.tags,_that.status,_that.visibility,_that.score,_that.matchedField,_that.snippet,_that.currentVer,_that.currentVersionAt,_that.createdById,_that.createdByName,_that.currentAuthorKind,_that.currentAuthorId,_that.currentAuthorName,_that.currentAuthorClientId,_that.currentSize,_that.currentSourceSha256,_that.publishedVer,_that.publishedSourceSha256,_that.currentScriptProfile,_that.publishedScriptProfile,_that.lastNoteAt,_that.revokedAt,_that.title,_that.description,_that.slug,_that.supersededBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'created_by_kind')  String createdByKind, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'score')  double score, @JsonKey(name: 'matched_field')  String matchedField, @JsonKey(name: 'snippet')  String snippet, @JsonKey(name: 'current_ver')  int? currentVer, @JsonKey(name: 'current_version_at')  DateTime? currentVersionAt, @JsonKey(name: 'created_by_id')  String? createdById, @JsonKey(name: 'created_by_name')  String? createdByName, @JsonKey(name: 'current_author_kind')  String? currentAuthorKind, @JsonKey(name: 'current_author_id')  String? currentAuthorId, @JsonKey(name: 'current_author_name')  String? currentAuthorName, @JsonKey(name: 'current_author_client_id')  String? currentAuthorClientId, @JsonKey(name: 'current_size')  int? currentSize, @JsonKey(name: 'current_source_sha256')  String? currentSourceSha256, @JsonKey(name: 'published_ver')  int? publishedVer, @JsonKey(name: 'published_source_sha256')  String? publishedSourceSha256, @JsonKey(name: 'current_script_profile')  String? currentScriptProfile, @JsonKey(name: 'published_script_profile')  String? publishedScriptProfile, @JsonKey(name: 'last_note_at')  DateTime? lastNoteAt, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy)  $default,) {final _that = this;
switch (_that) {
case _SearchHit():
return $default(_that.publicId,_that.createdAt,_that.updatedAt,_that.createdByKind,_that.openNotesForAgent,_that.openNotesForOperator,_that.tags,_that.status,_that.visibility,_that.score,_that.matchedField,_that.snippet,_that.currentVer,_that.currentVersionAt,_that.createdById,_that.createdByName,_that.currentAuthorKind,_that.currentAuthorId,_that.currentAuthorName,_that.currentAuthorClientId,_that.currentSize,_that.currentSourceSha256,_that.publishedVer,_that.publishedSourceSha256,_that.currentScriptProfile,_that.publishedScriptProfile,_that.lastNoteAt,_that.revokedAt,_that.title,_that.description,_that.slug,_that.supersededBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'created_by_kind')  String createdByKind, @JsonKey(name: 'open_notes_for_agent')  int openNotesForAgent, @JsonKey(name: 'open_notes_for_operator')  int openNotesForOperator, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'status')  String status, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'score')  double score, @JsonKey(name: 'matched_field')  String matchedField, @JsonKey(name: 'snippet')  String snippet, @JsonKey(name: 'current_ver')  int? currentVer, @JsonKey(name: 'current_version_at')  DateTime? currentVersionAt, @JsonKey(name: 'created_by_id')  String? createdById, @JsonKey(name: 'created_by_name')  String? createdByName, @JsonKey(name: 'current_author_kind')  String? currentAuthorKind, @JsonKey(name: 'current_author_id')  String? currentAuthorId, @JsonKey(name: 'current_author_name')  String? currentAuthorName, @JsonKey(name: 'current_author_client_id')  String? currentAuthorClientId, @JsonKey(name: 'current_size')  int? currentSize, @JsonKey(name: 'current_source_sha256')  String? currentSourceSha256, @JsonKey(name: 'published_ver')  int? publishedVer, @JsonKey(name: 'published_source_sha256')  String? publishedSourceSha256, @JsonKey(name: 'current_script_profile')  String? currentScriptProfile, @JsonKey(name: 'published_script_profile')  String? publishedScriptProfile, @JsonKey(name: 'last_note_at')  DateTime? lastNoteAt, @JsonKey(name: 'revoked_at')  DateTime? revokedAt, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'superseded_by')  String? supersededBy)?  $default,) {final _that = this;
switch (_that) {
case _SearchHit() when $default != null:
return $default(_that.publicId,_that.createdAt,_that.updatedAt,_that.createdByKind,_that.openNotesForAgent,_that.openNotesForOperator,_that.tags,_that.status,_that.visibility,_that.score,_that.matchedField,_that.snippet,_that.currentVer,_that.currentVersionAt,_that.createdById,_that.createdByName,_that.currentAuthorKind,_that.currentAuthorId,_that.currentAuthorName,_that.currentAuthorClientId,_that.currentSize,_that.currentSourceSha256,_that.publishedVer,_that.publishedSourceSha256,_that.currentScriptProfile,_that.publishedScriptProfile,_that.lastNoteAt,_that.revokedAt,_that.title,_that.description,_that.slug,_that.supersededBy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SearchHit extends SearchHit {
  const _SearchHit({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, @JsonKey(name: 'created_by_kind') required this.createdByKind, @JsonKey(name: 'open_notes_for_agent') required this.openNotesForAgent, @JsonKey(name: 'open_notes_for_operator') required this.openNotesForOperator, @JsonKey(name: 'tags') required final  List<String> tags, @JsonKey(name: 'status') required this.status, @JsonKey(name: 'visibility') required this.visibility, @JsonKey(name: 'score') required this.score, @JsonKey(name: 'matched_field') required this.matchedField, @JsonKey(name: 'snippet') required this.snippet, @JsonKey(name: 'current_ver') this.currentVer, @JsonKey(name: 'current_version_at') this.currentVersionAt, @JsonKey(name: 'created_by_id') this.createdById, @JsonKey(name: 'created_by_name') this.createdByName, @JsonKey(name: 'current_author_kind') this.currentAuthorKind, @JsonKey(name: 'current_author_id') this.currentAuthorId, @JsonKey(name: 'current_author_name') this.currentAuthorName, @JsonKey(name: 'current_author_client_id') this.currentAuthorClientId, @JsonKey(name: 'current_size') this.currentSize, @JsonKey(name: 'current_source_sha256') this.currentSourceSha256, @JsonKey(name: 'published_ver') this.publishedVer, @JsonKey(name: 'published_source_sha256') this.publishedSourceSha256, @JsonKey(name: 'current_script_profile') this.currentScriptProfile, @JsonKey(name: 'published_script_profile') this.publishedScriptProfile, @JsonKey(name: 'last_note_at') this.lastNoteAt, @JsonKey(name: 'revoked_at') this.revokedAt, @JsonKey(name: 'title') this.title, @JsonKey(name: 'description') this.description, @JsonKey(name: 'slug') this.slug, @JsonKey(name: 'superseded_by') this.supersededBy}): _tags = tags,super._();
  factory _SearchHit.fromJson(Map<String, dynamic> json) => _$SearchHitFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
@override@JsonKey(name: 'created_by_kind') final  String createdByKind;
@override@JsonKey(name: 'open_notes_for_agent') final  int openNotesForAgent;
@override@JsonKey(name: 'open_notes_for_operator') final  int openNotesForOperator;
 final  List<String> _tags;
@override@JsonKey(name: 'tags') List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey(name: 'status') final  String status;
@override@JsonKey(name: 'visibility') final  String visibility;
@override@JsonKey(name: 'score') final  double score;
@override@JsonKey(name: 'matched_field') final  String matchedField;
@override@JsonKey(name: 'snippet') final  String snippet;
@override@JsonKey(name: 'current_ver') final  int? currentVer;
@override@JsonKey(name: 'current_version_at') final  DateTime? currentVersionAt;
@override@JsonKey(name: 'created_by_id') final  String? createdById;
@override@JsonKey(name: 'created_by_name') final  String? createdByName;
@override@JsonKey(name: 'current_author_kind') final  String? currentAuthorKind;
@override@JsonKey(name: 'current_author_id') final  String? currentAuthorId;
@override@JsonKey(name: 'current_author_name') final  String? currentAuthorName;
@override@JsonKey(name: 'current_author_client_id') final  String? currentAuthorClientId;
@override@JsonKey(name: 'current_size') final  int? currentSize;
@override@JsonKey(name: 'current_source_sha256') final  String? currentSourceSha256;
@override@JsonKey(name: 'published_ver') final  int? publishedVer;
@override@JsonKey(name: 'published_source_sha256') final  String? publishedSourceSha256;
@override@JsonKey(name: 'current_script_profile') final  String? currentScriptProfile;
@override@JsonKey(name: 'published_script_profile') final  String? publishedScriptProfile;
@override@JsonKey(name: 'last_note_at') final  DateTime? lastNoteAt;
@override@JsonKey(name: 'revoked_at') final  DateTime? revokedAt;
@override@JsonKey(name: 'title') final  String? title;
@override@JsonKey(name: 'description') final  String? description;
@override@JsonKey(name: 'slug') final  String? slug;
@override@JsonKey(name: 'superseded_by') final  String? supersededBy;

/// Create a copy of SearchHit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchHitCopyWith<_SearchHit> get copyWith => __$SearchHitCopyWithImpl<_SearchHit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SearchHitToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchHit&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.createdByKind, createdByKind) || other.createdByKind == createdByKind)&&(identical(other.openNotesForAgent, openNotesForAgent) || other.openNotesForAgent == openNotesForAgent)&&(identical(other.openNotesForOperator, openNotesForOperator) || other.openNotesForOperator == openNotesForOperator)&&const DeepCollectionEquality().equals(other._tags, _tags)&&(identical(other.status, status) || other.status == status)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.score, score) || other.score == score)&&(identical(other.matchedField, matchedField) || other.matchedField == matchedField)&&(identical(other.snippet, snippet) || other.snippet == snippet)&&(identical(other.currentVer, currentVer) || other.currentVer == currentVer)&&(identical(other.currentVersionAt, currentVersionAt) || other.currentVersionAt == currentVersionAt)&&(identical(other.createdById, createdById) || other.createdById == createdById)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.currentAuthorKind, currentAuthorKind) || other.currentAuthorKind == currentAuthorKind)&&(identical(other.currentAuthorId, currentAuthorId) || other.currentAuthorId == currentAuthorId)&&(identical(other.currentAuthorName, currentAuthorName) || other.currentAuthorName == currentAuthorName)&&(identical(other.currentAuthorClientId, currentAuthorClientId) || other.currentAuthorClientId == currentAuthorClientId)&&(identical(other.currentSize, currentSize) || other.currentSize == currentSize)&&(identical(other.currentSourceSha256, currentSourceSha256) || other.currentSourceSha256 == currentSourceSha256)&&(identical(other.publishedVer, publishedVer) || other.publishedVer == publishedVer)&&(identical(other.publishedSourceSha256, publishedSourceSha256) || other.publishedSourceSha256 == publishedSourceSha256)&&(identical(other.currentScriptProfile, currentScriptProfile) || other.currentScriptProfile == currentScriptProfile)&&(identical(other.publishedScriptProfile, publishedScriptProfile) || other.publishedScriptProfile == publishedScriptProfile)&&(identical(other.lastNoteAt, lastNoteAt) || other.lastNoteAt == lastNoteAt)&&(identical(other.revokedAt, revokedAt) || other.revokedAt == revokedAt)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,publicId,createdAt,updatedAt,createdByKind,openNotesForAgent,openNotesForOperator,const DeepCollectionEquality().hash(_tags),status,visibility,score,matchedField,snippet,currentVer,currentVersionAt,createdById,createdByName,currentAuthorKind,currentAuthorId,currentAuthorName,currentAuthorClientId,currentSize,currentSourceSha256,publishedVer,publishedSourceSha256,currentScriptProfile,publishedScriptProfile,lastNoteAt,revokedAt,title,description,slug,supersededBy]);

@override
String toString() {
  return 'SearchHit(publicId: $publicId, createdAt: $createdAt, updatedAt: $updatedAt, createdByKind: $createdByKind, openNotesForAgent: $openNotesForAgent, openNotesForOperator: $openNotesForOperator, tags: $tags, status: $status, visibility: $visibility, score: $score, matchedField: $matchedField, snippet: $snippet, currentVer: $currentVer, currentVersionAt: $currentVersionAt, createdById: $createdById, createdByName: $createdByName, currentAuthorKind: $currentAuthorKind, currentAuthorId: $currentAuthorId, currentAuthorName: $currentAuthorName, currentAuthorClientId: $currentAuthorClientId, currentSize: $currentSize, currentSourceSha256: $currentSourceSha256, publishedVer: $publishedVer, publishedSourceSha256: $publishedSourceSha256, currentScriptProfile: $currentScriptProfile, publishedScriptProfile: $publishedScriptProfile, lastNoteAt: $lastNoteAt, revokedAt: $revokedAt, title: $title, description: $description, slug: $slug, supersededBy: $supersededBy)';
}


}

/// @nodoc
abstract mixin class _$SearchHitCopyWith<$Res> implements $SearchHitCopyWith<$Res> {
  factory _$SearchHitCopyWith(_SearchHit value, $Res Function(_SearchHit) _then) = __$SearchHitCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'created_by_kind') String createdByKind,@JsonKey(name: 'open_notes_for_agent') int openNotesForAgent,@JsonKey(name: 'open_notes_for_operator') int openNotesForOperator,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'status') String status,@JsonKey(name: 'visibility') String visibility,@JsonKey(name: 'score') double score,@JsonKey(name: 'matched_field') String matchedField,@JsonKey(name: 'snippet') String snippet,@JsonKey(name: 'current_ver') int? currentVer,@JsonKey(name: 'current_version_at') DateTime? currentVersionAt,@JsonKey(name: 'created_by_id') String? createdById,@JsonKey(name: 'created_by_name') String? createdByName,@JsonKey(name: 'current_author_kind') String? currentAuthorKind,@JsonKey(name: 'current_author_id') String? currentAuthorId,@JsonKey(name: 'current_author_name') String? currentAuthorName,@JsonKey(name: 'current_author_client_id') String? currentAuthorClientId,@JsonKey(name: 'current_size') int? currentSize,@JsonKey(name: 'current_source_sha256') String? currentSourceSha256,@JsonKey(name: 'published_ver') int? publishedVer,@JsonKey(name: 'published_source_sha256') String? publishedSourceSha256,@JsonKey(name: 'current_script_profile') String? currentScriptProfile,@JsonKey(name: 'published_script_profile') String? publishedScriptProfile,@JsonKey(name: 'last_note_at') DateTime? lastNoteAt,@JsonKey(name: 'revoked_at') DateTime? revokedAt,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'superseded_by') String? supersededBy
});




}
/// @nodoc
class __$SearchHitCopyWithImpl<$Res>
    implements _$SearchHitCopyWith<$Res> {
  __$SearchHitCopyWithImpl(this._self, this._then);

  final _SearchHit _self;
  final $Res Function(_SearchHit) _then;

/// Create a copy of SearchHit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? createdAt = null,Object? updatedAt = null,Object? createdByKind = null,Object? openNotesForAgent = null,Object? openNotesForOperator = null,Object? tags = null,Object? status = null,Object? visibility = null,Object? score = null,Object? matchedField = null,Object? snippet = null,Object? currentVer = freezed,Object? currentVersionAt = freezed,Object? createdById = freezed,Object? createdByName = freezed,Object? currentAuthorKind = freezed,Object? currentAuthorId = freezed,Object? currentAuthorName = freezed,Object? currentAuthorClientId = freezed,Object? currentSize = freezed,Object? currentSourceSha256 = freezed,Object? publishedVer = freezed,Object? publishedSourceSha256 = freezed,Object? currentScriptProfile = freezed,Object? publishedScriptProfile = freezed,Object? lastNoteAt = freezed,Object? revokedAt = freezed,Object? title = freezed,Object? description = freezed,Object? slug = freezed,Object? supersededBy = freezed,}) {
  return _then(_SearchHit(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByKind: null == createdByKind ? _self.createdByKind : createdByKind // ignore: cast_nullable_to_non_nullable
as String,openNotesForAgent: null == openNotesForAgent ? _self.openNotesForAgent : openNotesForAgent // ignore: cast_nullable_to_non_nullable
as int,openNotesForOperator: null == openNotesForOperator ? _self.openNotesForOperator : openNotesForOperator // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,matchedField: null == matchedField ? _self.matchedField : matchedField // ignore: cast_nullable_to_non_nullable
as String,snippet: null == snippet ? _self.snippet : snippet // ignore: cast_nullable_to_non_nullable
as String,currentVer: freezed == currentVer ? _self.currentVer : currentVer // ignore: cast_nullable_to_non_nullable
as int?,currentVersionAt: freezed == currentVersionAt ? _self.currentVersionAt : currentVersionAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdById: freezed == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String?,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorKind: freezed == currentAuthorKind ? _self.currentAuthorKind : currentAuthorKind // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorId: freezed == currentAuthorId ? _self.currentAuthorId : currentAuthorId // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorName: freezed == currentAuthorName ? _self.currentAuthorName : currentAuthorName // ignore: cast_nullable_to_non_nullable
as String?,currentAuthorClientId: freezed == currentAuthorClientId ? _self.currentAuthorClientId : currentAuthorClientId // ignore: cast_nullable_to_non_nullable
as String?,currentSize: freezed == currentSize ? _self.currentSize : currentSize // ignore: cast_nullable_to_non_nullable
as int?,currentSourceSha256: freezed == currentSourceSha256 ? _self.currentSourceSha256 : currentSourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,publishedVer: freezed == publishedVer ? _self.publishedVer : publishedVer // ignore: cast_nullable_to_non_nullable
as int?,publishedSourceSha256: freezed == publishedSourceSha256 ? _self.publishedSourceSha256 : publishedSourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,currentScriptProfile: freezed == currentScriptProfile ? _self.currentScriptProfile : currentScriptProfile // ignore: cast_nullable_to_non_nullable
as String?,publishedScriptProfile: freezed == publishedScriptProfile ? _self.publishedScriptProfile : publishedScriptProfile // ignore: cast_nullable_to_non_nullable
as String?,lastNoteAt: freezed == lastNoteAt ? _self.lastNoteAt : lastNoteAt // ignore: cast_nullable_to_non_nullable
as DateTime?,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SeedPlatformDocsResponse {

@JsonKey(name: 'seeded') List<SeedPlatformDocsResponseSeeded> get seeded;@JsonKey(name: 'ok') bool get ok;
/// Create a copy of SeedPlatformDocsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeedPlatformDocsResponseCopyWith<SeedPlatformDocsResponse> get copyWith => _$SeedPlatformDocsResponseCopyWithImpl<SeedPlatformDocsResponse>(this as SeedPlatformDocsResponse, _$identity);

  /// Serializes this SeedPlatformDocsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeedPlatformDocsResponse&&const DeepCollectionEquality().equals(other.seeded, seeded)&&(identical(other.ok, ok) || other.ok == ok));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(seeded),ok);

@override
String toString() {
  return 'SeedPlatformDocsResponse(seeded: $seeded, ok: $ok)';
}


}

/// @nodoc
abstract mixin class $SeedPlatformDocsResponseCopyWith<$Res>  {
  factory $SeedPlatformDocsResponseCopyWith(SeedPlatformDocsResponse value, $Res Function(SeedPlatformDocsResponse) _then) = _$SeedPlatformDocsResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'seeded') List<SeedPlatformDocsResponseSeeded> seeded,@JsonKey(name: 'ok') bool ok
});




}
/// @nodoc
class _$SeedPlatformDocsResponseCopyWithImpl<$Res>
    implements $SeedPlatformDocsResponseCopyWith<$Res> {
  _$SeedPlatformDocsResponseCopyWithImpl(this._self, this._then);

  final SeedPlatformDocsResponse _self;
  final $Res Function(SeedPlatformDocsResponse) _then;

/// Create a copy of SeedPlatformDocsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seeded = null,Object? ok = null,}) {
  return _then(_self.copyWith(
seeded: null == seeded ? _self.seeded : seeded // ignore: cast_nullable_to_non_nullable
as List<SeedPlatformDocsResponseSeeded>,ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SeedPlatformDocsResponse].
extension SeedPlatformDocsResponsePatterns on SeedPlatformDocsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeedPlatformDocsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeedPlatformDocsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeedPlatformDocsResponse value)  $default,){
final _that = this;
switch (_that) {
case _SeedPlatformDocsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeedPlatformDocsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SeedPlatformDocsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'seeded')  List<SeedPlatformDocsResponseSeeded> seeded, @JsonKey(name: 'ok')  bool ok)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeedPlatformDocsResponse() when $default != null:
return $default(_that.seeded,_that.ok);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'seeded')  List<SeedPlatformDocsResponseSeeded> seeded, @JsonKey(name: 'ok')  bool ok)  $default,) {final _that = this;
switch (_that) {
case _SeedPlatformDocsResponse():
return $default(_that.seeded,_that.ok);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'seeded')  List<SeedPlatformDocsResponseSeeded> seeded, @JsonKey(name: 'ok')  bool ok)?  $default,) {final _that = this;
switch (_that) {
case _SeedPlatformDocsResponse() when $default != null:
return $default(_that.seeded,_that.ok);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SeedPlatformDocsResponse implements SeedPlatformDocsResponse {
  const _SeedPlatformDocsResponse({@JsonKey(name: 'seeded') required final  List<SeedPlatformDocsResponseSeeded> seeded, @JsonKey(name: 'ok') required this.ok}): _seeded = seeded;
  factory _SeedPlatformDocsResponse.fromJson(Map<String, dynamic> json) => _$SeedPlatformDocsResponseFromJson(json);

 final  List<SeedPlatformDocsResponseSeeded> _seeded;
@override@JsonKey(name: 'seeded') List<SeedPlatformDocsResponseSeeded> get seeded {
  if (_seeded is EqualUnmodifiableListView) return _seeded;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_seeded);
}

@override@JsonKey(name: 'ok') final  bool ok;

/// Create a copy of SeedPlatformDocsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeedPlatformDocsResponseCopyWith<_SeedPlatformDocsResponse> get copyWith => __$SeedPlatformDocsResponseCopyWithImpl<_SeedPlatformDocsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeedPlatformDocsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeedPlatformDocsResponse&&const DeepCollectionEquality().equals(other._seeded, _seeded)&&(identical(other.ok, ok) || other.ok == ok));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_seeded),ok);

@override
String toString() {
  return 'SeedPlatformDocsResponse(seeded: $seeded, ok: $ok)';
}


}

/// @nodoc
abstract mixin class _$SeedPlatformDocsResponseCopyWith<$Res> implements $SeedPlatformDocsResponseCopyWith<$Res> {
  factory _$SeedPlatformDocsResponseCopyWith(_SeedPlatformDocsResponse value, $Res Function(_SeedPlatformDocsResponse) _then) = __$SeedPlatformDocsResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'seeded') List<SeedPlatformDocsResponseSeeded> seeded,@JsonKey(name: 'ok') bool ok
});




}
/// @nodoc
class __$SeedPlatformDocsResponseCopyWithImpl<$Res>
    implements _$SeedPlatformDocsResponseCopyWith<$Res> {
  __$SeedPlatformDocsResponseCopyWithImpl(this._self, this._then);

  final _SeedPlatformDocsResponse _self;
  final $Res Function(_SeedPlatformDocsResponse) _then;

/// Create a copy of SeedPlatformDocsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seeded = null,Object? ok = null,}) {
  return _then(_SeedPlatformDocsResponse(
seeded: null == seeded ? _self._seeded : seeded // ignore: cast_nullable_to_non_nullable
as List<SeedPlatformDocsResponseSeeded>,ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$SeedPlatformDocsResponseSeeded {

@JsonKey(name: 'name') String get name;@JsonKey(name: 'slug') String get slug;@JsonKey(name: 'action') String get action;@JsonKey(name: 'detail') String? get detail;
/// Create a copy of SeedPlatformDocsResponseSeeded
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeedPlatformDocsResponseSeededCopyWith<SeedPlatformDocsResponseSeeded> get copyWith => _$SeedPlatformDocsResponseSeededCopyWithImpl<SeedPlatformDocsResponseSeeded>(this as SeedPlatformDocsResponseSeeded, _$identity);

  /// Serializes this SeedPlatformDocsResponseSeeded to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeedPlatformDocsResponseSeeded&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.action, action) || other.action == action)&&(identical(other.detail, detail) || other.detail == detail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,slug,action,detail);

@override
String toString() {
  return 'SeedPlatformDocsResponseSeeded(name: $name, slug: $slug, action: $action, detail: $detail)';
}


}

/// @nodoc
abstract mixin class $SeedPlatformDocsResponseSeededCopyWith<$Res>  {
  factory $SeedPlatformDocsResponseSeededCopyWith(SeedPlatformDocsResponseSeeded value, $Res Function(SeedPlatformDocsResponseSeeded) _then) = _$SeedPlatformDocsResponseSeededCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'name') String name,@JsonKey(name: 'slug') String slug,@JsonKey(name: 'action') String action,@JsonKey(name: 'detail') String? detail
});




}
/// @nodoc
class _$SeedPlatformDocsResponseSeededCopyWithImpl<$Res>
    implements $SeedPlatformDocsResponseSeededCopyWith<$Res> {
  _$SeedPlatformDocsResponseSeededCopyWithImpl(this._self, this._then);

  final SeedPlatformDocsResponseSeeded _self;
  final $Res Function(SeedPlatformDocsResponseSeeded) _then;

/// Create a copy of SeedPlatformDocsResponseSeeded
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? slug = null,Object? action = null,Object? detail = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SeedPlatformDocsResponseSeeded].
extension SeedPlatformDocsResponseSeededPatterns on SeedPlatformDocsResponseSeeded {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeedPlatformDocsResponseSeeded value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeedPlatformDocsResponseSeeded() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeedPlatformDocsResponseSeeded value)  $default,){
final _that = this;
switch (_that) {
case _SeedPlatformDocsResponseSeeded():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeedPlatformDocsResponseSeeded value)?  $default,){
final _that = this;
switch (_that) {
case _SeedPlatformDocsResponseSeeded() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'name')  String name, @JsonKey(name: 'slug')  String slug, @JsonKey(name: 'action')  String action, @JsonKey(name: 'detail')  String? detail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeedPlatformDocsResponseSeeded() when $default != null:
return $default(_that.name,_that.slug,_that.action,_that.detail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'name')  String name, @JsonKey(name: 'slug')  String slug, @JsonKey(name: 'action')  String action, @JsonKey(name: 'detail')  String? detail)  $default,) {final _that = this;
switch (_that) {
case _SeedPlatformDocsResponseSeeded():
return $default(_that.name,_that.slug,_that.action,_that.detail);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'name')  String name, @JsonKey(name: 'slug')  String slug, @JsonKey(name: 'action')  String action, @JsonKey(name: 'detail')  String? detail)?  $default,) {final _that = this;
switch (_that) {
case _SeedPlatformDocsResponseSeeded() when $default != null:
return $default(_that.name,_that.slug,_that.action,_that.detail);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SeedPlatformDocsResponseSeeded implements SeedPlatformDocsResponseSeeded {
  const _SeedPlatformDocsResponseSeeded({@JsonKey(name: 'name') required this.name, @JsonKey(name: 'slug') required this.slug, @JsonKey(name: 'action') required this.action, @JsonKey(name: 'detail') this.detail});
  factory _SeedPlatformDocsResponseSeeded.fromJson(Map<String, dynamic> json) => _$SeedPlatformDocsResponseSeededFromJson(json);

@override@JsonKey(name: 'name') final  String name;
@override@JsonKey(name: 'slug') final  String slug;
@override@JsonKey(name: 'action') final  String action;
@override@JsonKey(name: 'detail') final  String? detail;

/// Create a copy of SeedPlatformDocsResponseSeeded
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeedPlatformDocsResponseSeededCopyWith<_SeedPlatformDocsResponseSeeded> get copyWith => __$SeedPlatformDocsResponseSeededCopyWithImpl<_SeedPlatformDocsResponseSeeded>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeedPlatformDocsResponseSeededToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeedPlatformDocsResponseSeeded&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.action, action) || other.action == action)&&(identical(other.detail, detail) || other.detail == detail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,slug,action,detail);

@override
String toString() {
  return 'SeedPlatformDocsResponseSeeded(name: $name, slug: $slug, action: $action, detail: $detail)';
}


}

/// @nodoc
abstract mixin class _$SeedPlatformDocsResponseSeededCopyWith<$Res> implements $SeedPlatformDocsResponseSeededCopyWith<$Res> {
  factory _$SeedPlatformDocsResponseSeededCopyWith(_SeedPlatformDocsResponseSeeded value, $Res Function(_SeedPlatformDocsResponseSeeded) _then) = __$SeedPlatformDocsResponseSeededCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'name') String name,@JsonKey(name: 'slug') String slug,@JsonKey(name: 'action') String action,@JsonKey(name: 'detail') String? detail
});




}
/// @nodoc
class __$SeedPlatformDocsResponseSeededCopyWithImpl<$Res>
    implements _$SeedPlatformDocsResponseSeededCopyWith<$Res> {
  __$SeedPlatformDocsResponseSeededCopyWithImpl(this._self, this._then);

  final _SeedPlatformDocsResponseSeeded _self;
  final $Res Function(_SeedPlatformDocsResponseSeeded) _then;

/// Create a copy of SeedPlatformDocsResponseSeeded
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? slug = null,Object? action = null,Object? detail = freezed,}) {
  return _then(_SeedPlatformDocsResponseSeeded(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SetDocumentSlugResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'redirected') bool get redirected;@JsonKey(name: 'slug') String? get slug;@JsonKey(name: 'retired') String? get retired;
/// Create a copy of SetDocumentSlugResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetDocumentSlugResponseCopyWith<SetDocumentSlugResponse> get copyWith => _$SetDocumentSlugResponseCopyWithImpl<SetDocumentSlugResponse>(this as SetDocumentSlugResponse, _$identity);

  /// Serializes this SetDocumentSlugResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetDocumentSlugResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.redirected, redirected) || other.redirected == redirected)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.retired, retired) || other.retired == retired));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,redirected,slug,retired);

@override
String toString() {
  return 'SetDocumentSlugResponse(publicId: $publicId, redirected: $redirected, slug: $slug, retired: $retired)';
}


}

/// @nodoc
abstract mixin class $SetDocumentSlugResponseCopyWith<$Res>  {
  factory $SetDocumentSlugResponseCopyWith(SetDocumentSlugResponse value, $Res Function(SetDocumentSlugResponse) _then) = _$SetDocumentSlugResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'redirected') bool redirected,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'retired') String? retired
});




}
/// @nodoc
class _$SetDocumentSlugResponseCopyWithImpl<$Res>
    implements $SetDocumentSlugResponseCopyWith<$Res> {
  _$SetDocumentSlugResponseCopyWithImpl(this._self, this._then);

  final SetDocumentSlugResponse _self;
  final $Res Function(SetDocumentSlugResponse) _then;

/// Create a copy of SetDocumentSlugResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? redirected = null,Object? slug = freezed,Object? retired = freezed,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,redirected: null == redirected ? _self.redirected : redirected // ignore: cast_nullable_to_non_nullable
as bool,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,retired: freezed == retired ? _self.retired : retired // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SetDocumentSlugResponse].
extension SetDocumentSlugResponsePatterns on SetDocumentSlugResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetDocumentSlugResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetDocumentSlugResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetDocumentSlugResponse value)  $default,){
final _that = this;
switch (_that) {
case _SetDocumentSlugResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetDocumentSlugResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SetDocumentSlugResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'redirected')  bool redirected, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'retired')  String? retired)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetDocumentSlugResponse() when $default != null:
return $default(_that.publicId,_that.redirected,_that.slug,_that.retired);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'redirected')  bool redirected, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'retired')  String? retired)  $default,) {final _that = this;
switch (_that) {
case _SetDocumentSlugResponse():
return $default(_that.publicId,_that.redirected,_that.slug,_that.retired);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'redirected')  bool redirected, @JsonKey(name: 'slug')  String? slug, @JsonKey(name: 'retired')  String? retired)?  $default,) {final _that = this;
switch (_that) {
case _SetDocumentSlugResponse() when $default != null:
return $default(_that.publicId,_that.redirected,_that.slug,_that.retired);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SetDocumentSlugResponse implements SetDocumentSlugResponse {
  const _SetDocumentSlugResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'redirected') required this.redirected, @JsonKey(name: 'slug') this.slug, @JsonKey(name: 'retired') this.retired});
  factory _SetDocumentSlugResponse.fromJson(Map<String, dynamic> json) => _$SetDocumentSlugResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'redirected') final  bool redirected;
@override@JsonKey(name: 'slug') final  String? slug;
@override@JsonKey(name: 'retired') final  String? retired;

/// Create a copy of SetDocumentSlugResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetDocumentSlugResponseCopyWith<_SetDocumentSlugResponse> get copyWith => __$SetDocumentSlugResponseCopyWithImpl<_SetDocumentSlugResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SetDocumentSlugResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetDocumentSlugResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.redirected, redirected) || other.redirected == redirected)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.retired, retired) || other.retired == retired));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,redirected,slug,retired);

@override
String toString() {
  return 'SetDocumentSlugResponse(publicId: $publicId, redirected: $redirected, slug: $slug, retired: $retired)';
}


}

/// @nodoc
abstract mixin class _$SetDocumentSlugResponseCopyWith<$Res> implements $SetDocumentSlugResponseCopyWith<$Res> {
  factory _$SetDocumentSlugResponseCopyWith(_SetDocumentSlugResponse value, $Res Function(_SetDocumentSlugResponse) _then) = __$SetDocumentSlugResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'redirected') bool redirected,@JsonKey(name: 'slug') String? slug,@JsonKey(name: 'retired') String? retired
});




}
/// @nodoc
class __$SetDocumentSlugResponseCopyWithImpl<$Res>
    implements _$SetDocumentSlugResponseCopyWith<$Res> {
  __$SetDocumentSlugResponseCopyWithImpl(this._self, this._then);

  final _SetDocumentSlugResponse _self;
  final $Res Function(_SetDocumentSlugResponse) _then;

/// Create a copy of SetDocumentSlugResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? redirected = null,Object? slug = freezed,Object? retired = freezed,}) {
  return _then(_SetDocumentSlugResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,redirected: null == redirected ? _self.redirected : redirected // ignore: cast_nullable_to_non_nullable
as bool,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,retired: freezed == retired ? _self.retired : retired // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SetDocumentStatusResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'status') String get status;@JsonKey(name: 'superseded_by') String? get supersededBy;
/// Create a copy of SetDocumentStatusResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetDocumentStatusResponseCopyWith<SetDocumentStatusResponse> get copyWith => _$SetDocumentStatusResponseCopyWithImpl<SetDocumentStatusResponse>(this as SetDocumentStatusResponse, _$identity);

  /// Serializes this SetDocumentStatusResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetDocumentStatusResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.status, status) || other.status == status)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,status,supersededBy);

@override
String toString() {
  return 'SetDocumentStatusResponse(publicId: $publicId, status: $status, supersededBy: $supersededBy)';
}


}

/// @nodoc
abstract mixin class $SetDocumentStatusResponseCopyWith<$Res>  {
  factory $SetDocumentStatusResponseCopyWith(SetDocumentStatusResponse value, $Res Function(SetDocumentStatusResponse) _then) = _$SetDocumentStatusResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'status') String status,@JsonKey(name: 'superseded_by') String? supersededBy
});




}
/// @nodoc
class _$SetDocumentStatusResponseCopyWithImpl<$Res>
    implements $SetDocumentStatusResponseCopyWith<$Res> {
  _$SetDocumentStatusResponseCopyWithImpl(this._self, this._then);

  final SetDocumentStatusResponse _self;
  final $Res Function(SetDocumentStatusResponse) _then;

/// Create a copy of SetDocumentStatusResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? status = null,Object? supersededBy = freezed,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SetDocumentStatusResponse].
extension SetDocumentStatusResponsePatterns on SetDocumentStatusResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetDocumentStatusResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetDocumentStatusResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetDocumentStatusResponse value)  $default,){
final _that = this;
switch (_that) {
case _SetDocumentStatusResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetDocumentStatusResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SetDocumentStatusResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'status')  String status, @JsonKey(name: 'superseded_by')  String? supersededBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetDocumentStatusResponse() when $default != null:
return $default(_that.publicId,_that.status,_that.supersededBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'status')  String status, @JsonKey(name: 'superseded_by')  String? supersededBy)  $default,) {final _that = this;
switch (_that) {
case _SetDocumentStatusResponse():
return $default(_that.publicId,_that.status,_that.supersededBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'status')  String status, @JsonKey(name: 'superseded_by')  String? supersededBy)?  $default,) {final _that = this;
switch (_that) {
case _SetDocumentStatusResponse() when $default != null:
return $default(_that.publicId,_that.status,_that.supersededBy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SetDocumentStatusResponse implements SetDocumentStatusResponse {
  const _SetDocumentStatusResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'status') required this.status, @JsonKey(name: 'superseded_by') this.supersededBy});
  factory _SetDocumentStatusResponse.fromJson(Map<String, dynamic> json) => _$SetDocumentStatusResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'status') final  String status;
@override@JsonKey(name: 'superseded_by') final  String? supersededBy;

/// Create a copy of SetDocumentStatusResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetDocumentStatusResponseCopyWith<_SetDocumentStatusResponse> get copyWith => __$SetDocumentStatusResponseCopyWithImpl<_SetDocumentStatusResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SetDocumentStatusResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetDocumentStatusResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.status, status) || other.status == status)&&(identical(other.supersededBy, supersededBy) || other.supersededBy == supersededBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,status,supersededBy);

@override
String toString() {
  return 'SetDocumentStatusResponse(publicId: $publicId, status: $status, supersededBy: $supersededBy)';
}


}

/// @nodoc
abstract mixin class _$SetDocumentStatusResponseCopyWith<$Res> implements $SetDocumentStatusResponseCopyWith<$Res> {
  factory _$SetDocumentStatusResponseCopyWith(_SetDocumentStatusResponse value, $Res Function(_SetDocumentStatusResponse) _then) = __$SetDocumentStatusResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'status') String status,@JsonKey(name: 'superseded_by') String? supersededBy
});




}
/// @nodoc
class __$SetDocumentStatusResponseCopyWithImpl<$Res>
    implements _$SetDocumentStatusResponseCopyWith<$Res> {
  __$SetDocumentStatusResponseCopyWithImpl(this._self, this._then);

  final _SetDocumentStatusResponse _self;
  final $Res Function(_SetDocumentStatusResponse) _then;

/// Create a copy of SetDocumentStatusResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? status = null,Object? supersededBy = freezed,}) {
  return _then(_SetDocumentStatusResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,supersededBy: freezed == supersededBy ? _self.supersededBy : supersededBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SetDocumentTagsResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'tags') List<String> get tags;
/// Create a copy of SetDocumentTagsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetDocumentTagsResponseCopyWith<SetDocumentTagsResponse> get copyWith => _$SetDocumentTagsResponseCopyWithImpl<SetDocumentTagsResponse>(this as SetDocumentTagsResponse, _$identity);

  /// Serializes this SetDocumentTagsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetDocumentTagsResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&const DeepCollectionEquality().equals(other.tags, tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,const DeepCollectionEquality().hash(tags));

@override
String toString() {
  return 'SetDocumentTagsResponse(publicId: $publicId, tags: $tags)';
}


}

/// @nodoc
abstract mixin class $SetDocumentTagsResponseCopyWith<$Res>  {
  factory $SetDocumentTagsResponseCopyWith(SetDocumentTagsResponse value, $Res Function(SetDocumentTagsResponse) _then) = _$SetDocumentTagsResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'tags') List<String> tags
});




}
/// @nodoc
class _$SetDocumentTagsResponseCopyWithImpl<$Res>
    implements $SetDocumentTagsResponseCopyWith<$Res> {
  _$SetDocumentTagsResponseCopyWithImpl(this._self, this._then);

  final SetDocumentTagsResponse _self;
  final $Res Function(SetDocumentTagsResponse) _then;

/// Create a copy of SetDocumentTagsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? tags = null,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [SetDocumentTagsResponse].
extension SetDocumentTagsResponsePatterns on SetDocumentTagsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetDocumentTagsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetDocumentTagsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetDocumentTagsResponse value)  $default,){
final _that = this;
switch (_that) {
case _SetDocumentTagsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetDocumentTagsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SetDocumentTagsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'tags')  List<String> tags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetDocumentTagsResponse() when $default != null:
return $default(_that.publicId,_that.tags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'tags')  List<String> tags)  $default,) {final _that = this;
switch (_that) {
case _SetDocumentTagsResponse():
return $default(_that.publicId,_that.tags);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'tags')  List<String> tags)?  $default,) {final _that = this;
switch (_that) {
case _SetDocumentTagsResponse() when $default != null:
return $default(_that.publicId,_that.tags);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SetDocumentTagsResponse implements SetDocumentTagsResponse {
  const _SetDocumentTagsResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'tags') required final  List<String> tags}): _tags = tags;
  factory _SetDocumentTagsResponse.fromJson(Map<String, dynamic> json) => _$SetDocumentTagsResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
 final  List<String> _tags;
@override@JsonKey(name: 'tags') List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of SetDocumentTagsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetDocumentTagsResponseCopyWith<_SetDocumentTagsResponse> get copyWith => __$SetDocumentTagsResponseCopyWithImpl<_SetDocumentTagsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SetDocumentTagsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetDocumentTagsResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&const DeepCollectionEquality().equals(other._tags, _tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,const DeepCollectionEquality().hash(_tags));

@override
String toString() {
  return 'SetDocumentTagsResponse(publicId: $publicId, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$SetDocumentTagsResponseCopyWith<$Res> implements $SetDocumentTagsResponseCopyWith<$Res> {
  factory _$SetDocumentTagsResponseCopyWith(_SetDocumentTagsResponse value, $Res Function(_SetDocumentTagsResponse) _then) = __$SetDocumentTagsResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'tags') List<String> tags
});




}
/// @nodoc
class __$SetDocumentTagsResponseCopyWithImpl<$Res>
    implements _$SetDocumentTagsResponseCopyWith<$Res> {
  __$SetDocumentTagsResponseCopyWithImpl(this._self, this._then);

  final _SetDocumentTagsResponse _self;
  final $Res Function(_SetDocumentTagsResponse) _then;

/// Create a copy of SetDocumentTagsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? tags = null,}) {
  return _then(_SetDocumentTagsResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$SetDocumentVisibilityResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'visibility') String get visibility;
/// Create a copy of SetDocumentVisibilityResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetDocumentVisibilityResponseCopyWith<SetDocumentVisibilityResponse> get copyWith => _$SetDocumentVisibilityResponseCopyWithImpl<SetDocumentVisibilityResponse>(this as SetDocumentVisibilityResponse, _$identity);

  /// Serializes this SetDocumentVisibilityResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetDocumentVisibilityResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.visibility, visibility) || other.visibility == visibility));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,visibility);

@override
String toString() {
  return 'SetDocumentVisibilityResponse(publicId: $publicId, visibility: $visibility)';
}


}

/// @nodoc
abstract mixin class $SetDocumentVisibilityResponseCopyWith<$Res>  {
  factory $SetDocumentVisibilityResponseCopyWith(SetDocumentVisibilityResponse value, $Res Function(SetDocumentVisibilityResponse) _then) = _$SetDocumentVisibilityResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'visibility') String visibility
});




}
/// @nodoc
class _$SetDocumentVisibilityResponseCopyWithImpl<$Res>
    implements $SetDocumentVisibilityResponseCopyWith<$Res> {
  _$SetDocumentVisibilityResponseCopyWithImpl(this._self, this._then);

  final SetDocumentVisibilityResponse _self;
  final $Res Function(SetDocumentVisibilityResponse) _then;

/// Create a copy of SetDocumentVisibilityResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? visibility = null,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SetDocumentVisibilityResponse].
extension SetDocumentVisibilityResponsePatterns on SetDocumentVisibilityResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetDocumentVisibilityResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetDocumentVisibilityResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetDocumentVisibilityResponse value)  $default,){
final _that = this;
switch (_that) {
case _SetDocumentVisibilityResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetDocumentVisibilityResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SetDocumentVisibilityResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'visibility')  String visibility)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetDocumentVisibilityResponse() when $default != null:
return $default(_that.publicId,_that.visibility);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'visibility')  String visibility)  $default,) {final _that = this;
switch (_that) {
case _SetDocumentVisibilityResponse():
return $default(_that.publicId,_that.visibility);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'visibility')  String visibility)?  $default,) {final _that = this;
switch (_that) {
case _SetDocumentVisibilityResponse() when $default != null:
return $default(_that.publicId,_that.visibility);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SetDocumentVisibilityResponse implements SetDocumentVisibilityResponse {
  const _SetDocumentVisibilityResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'visibility') required this.visibility});
  factory _SetDocumentVisibilityResponse.fromJson(Map<String, dynamic> json) => _$SetDocumentVisibilityResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'visibility') final  String visibility;

/// Create a copy of SetDocumentVisibilityResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetDocumentVisibilityResponseCopyWith<_SetDocumentVisibilityResponse> get copyWith => __$SetDocumentVisibilityResponseCopyWithImpl<_SetDocumentVisibilityResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SetDocumentVisibilityResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetDocumentVisibilityResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.visibility, visibility) || other.visibility == visibility));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,visibility);

@override
String toString() {
  return 'SetDocumentVisibilityResponse(publicId: $publicId, visibility: $visibility)';
}


}

/// @nodoc
abstract mixin class _$SetDocumentVisibilityResponseCopyWith<$Res> implements $SetDocumentVisibilityResponseCopyWith<$Res> {
  factory _$SetDocumentVisibilityResponseCopyWith(_SetDocumentVisibilityResponse value, $Res Function(_SetDocumentVisibilityResponse) _then) = __$SetDocumentVisibilityResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'visibility') String visibility
});




}
/// @nodoc
class __$SetDocumentVisibilityResponseCopyWithImpl<$Res>
    implements _$SetDocumentVisibilityResponseCopyWith<$Res> {
  __$SetDocumentVisibilityResponseCopyWithImpl(this._self, this._then);

  final _SetDocumentVisibilityResponse _self;
  final $Res Function(_SetDocumentVisibilityResponse) _then;

/// Create a copy of SetDocumentVisibilityResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? visibility = null,}) {
  return _then(_SetDocumentVisibilityResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SetSlugRedirectResponse {

@JsonKey(name: 'slug') String get slug;@JsonKey(name: 'redirect_to') String get redirectTo;@JsonKey(name: 'target_slug') String? get targetSlug;@JsonKey(name: 'target_title') String? get targetTitle;
/// Create a copy of SetSlugRedirectResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetSlugRedirectResponseCopyWith<SetSlugRedirectResponse> get copyWith => _$SetSlugRedirectResponseCopyWithImpl<SetSlugRedirectResponse>(this as SetSlugRedirectResponse, _$identity);

  /// Serializes this SetSlugRedirectResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetSlugRedirectResponse&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.redirectTo, redirectTo) || other.redirectTo == redirectTo)&&(identical(other.targetSlug, targetSlug) || other.targetSlug == targetSlug)&&(identical(other.targetTitle, targetTitle) || other.targetTitle == targetTitle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,slug,redirectTo,targetSlug,targetTitle);

@override
String toString() {
  return 'SetSlugRedirectResponse(slug: $slug, redirectTo: $redirectTo, targetSlug: $targetSlug, targetTitle: $targetTitle)';
}


}

/// @nodoc
abstract mixin class $SetSlugRedirectResponseCopyWith<$Res>  {
  factory $SetSlugRedirectResponseCopyWith(SetSlugRedirectResponse value, $Res Function(SetSlugRedirectResponse) _then) = _$SetSlugRedirectResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'slug') String slug,@JsonKey(name: 'redirect_to') String redirectTo,@JsonKey(name: 'target_slug') String? targetSlug,@JsonKey(name: 'target_title') String? targetTitle
});




}
/// @nodoc
class _$SetSlugRedirectResponseCopyWithImpl<$Res>
    implements $SetSlugRedirectResponseCopyWith<$Res> {
  _$SetSlugRedirectResponseCopyWithImpl(this._self, this._then);

  final SetSlugRedirectResponse _self;
  final $Res Function(SetSlugRedirectResponse) _then;

/// Create a copy of SetSlugRedirectResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slug = null,Object? redirectTo = null,Object? targetSlug = freezed,Object? targetTitle = freezed,}) {
  return _then(_self.copyWith(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,redirectTo: null == redirectTo ? _self.redirectTo : redirectTo // ignore: cast_nullable_to_non_nullable
as String,targetSlug: freezed == targetSlug ? _self.targetSlug : targetSlug // ignore: cast_nullable_to_non_nullable
as String?,targetTitle: freezed == targetTitle ? _self.targetTitle : targetTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SetSlugRedirectResponse].
extension SetSlugRedirectResponsePatterns on SetSlugRedirectResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetSlugRedirectResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetSlugRedirectResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetSlugRedirectResponse value)  $default,){
final _that = this;
switch (_that) {
case _SetSlugRedirectResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetSlugRedirectResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SetSlugRedirectResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'slug')  String slug, @JsonKey(name: 'redirect_to')  String redirectTo, @JsonKey(name: 'target_slug')  String? targetSlug, @JsonKey(name: 'target_title')  String? targetTitle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetSlugRedirectResponse() when $default != null:
return $default(_that.slug,_that.redirectTo,_that.targetSlug,_that.targetTitle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'slug')  String slug, @JsonKey(name: 'redirect_to')  String redirectTo, @JsonKey(name: 'target_slug')  String? targetSlug, @JsonKey(name: 'target_title')  String? targetTitle)  $default,) {final _that = this;
switch (_that) {
case _SetSlugRedirectResponse():
return $default(_that.slug,_that.redirectTo,_that.targetSlug,_that.targetTitle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'slug')  String slug, @JsonKey(name: 'redirect_to')  String redirectTo, @JsonKey(name: 'target_slug')  String? targetSlug, @JsonKey(name: 'target_title')  String? targetTitle)?  $default,) {final _that = this;
switch (_that) {
case _SetSlugRedirectResponse() when $default != null:
return $default(_that.slug,_that.redirectTo,_that.targetSlug,_that.targetTitle);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SetSlugRedirectResponse implements SetSlugRedirectResponse {
  const _SetSlugRedirectResponse({@JsonKey(name: 'slug') required this.slug, @JsonKey(name: 'redirect_to') required this.redirectTo, @JsonKey(name: 'target_slug') this.targetSlug, @JsonKey(name: 'target_title') this.targetTitle});
  factory _SetSlugRedirectResponse.fromJson(Map<String, dynamic> json) => _$SetSlugRedirectResponseFromJson(json);

@override@JsonKey(name: 'slug') final  String slug;
@override@JsonKey(name: 'redirect_to') final  String redirectTo;
@override@JsonKey(name: 'target_slug') final  String? targetSlug;
@override@JsonKey(name: 'target_title') final  String? targetTitle;

/// Create a copy of SetSlugRedirectResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetSlugRedirectResponseCopyWith<_SetSlugRedirectResponse> get copyWith => __$SetSlugRedirectResponseCopyWithImpl<_SetSlugRedirectResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SetSlugRedirectResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetSlugRedirectResponse&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.redirectTo, redirectTo) || other.redirectTo == redirectTo)&&(identical(other.targetSlug, targetSlug) || other.targetSlug == targetSlug)&&(identical(other.targetTitle, targetTitle) || other.targetTitle == targetTitle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,slug,redirectTo,targetSlug,targetTitle);

@override
String toString() {
  return 'SetSlugRedirectResponse(slug: $slug, redirectTo: $redirectTo, targetSlug: $targetSlug, targetTitle: $targetTitle)';
}


}

/// @nodoc
abstract mixin class _$SetSlugRedirectResponseCopyWith<$Res> implements $SetSlugRedirectResponseCopyWith<$Res> {
  factory _$SetSlugRedirectResponseCopyWith(_SetSlugRedirectResponse value, $Res Function(_SetSlugRedirectResponse) _then) = __$SetSlugRedirectResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'slug') String slug,@JsonKey(name: 'redirect_to') String redirectTo,@JsonKey(name: 'target_slug') String? targetSlug,@JsonKey(name: 'target_title') String? targetTitle
});




}
/// @nodoc
class __$SetSlugRedirectResponseCopyWithImpl<$Res>
    implements _$SetSlugRedirectResponseCopyWith<$Res> {
  __$SetSlugRedirectResponseCopyWithImpl(this._self, this._then);

  final _SetSlugRedirectResponse _self;
  final $Res Function(_SetSlugRedirectResponse) _then;

/// Create a copy of SetSlugRedirectResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slug = null,Object? redirectTo = null,Object? targetSlug = freezed,Object? targetTitle = freezed,}) {
  return _then(_SetSlugRedirectResponse(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,redirectTo: null == redirectTo ? _self.redirectTo : redirectTo // ignore: cast_nullable_to_non_nullable
as String,targetSlug: freezed == targetSlug ? _self.targetSlug : targetSlug // ignore: cast_nullable_to_non_nullable
as String?,targetTitle: freezed == targetTitle ? _self.targetTitle : targetTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$WriteResponse {

@JsonKey(name: 'public_id') String get publicId;@JsonKey(name: 'url') String get url;@JsonKey(name: 'version') int get version;@JsonKey(name: 'unchanged') bool get unchanged;@JsonKey(name: 'size_bytes') int get sizeBytes;@JsonKey(name: 'sanitizer_v') String get sanitizerV;@JsonKey(name: 'modified') bool get modified;@JsonKey(name: 'stripped') List<String> get stripped;@JsonKey(name: 'will_not_render') List<String> get willNotRender;@JsonKey(name: 'script_profile') String get scriptProfile;@JsonKey(name: 'visibility') String get visibility;@JsonKey(name: 'tags') List<String> get tags;@JsonKey(name: 'source_sha256') String? get sourceSha256;@JsonKey(name: 'published_version') int? get publishedVersion;@JsonKey(name: 'title') String? get title;@JsonKey(name: 'description') String? get description;@JsonKey(name: 'slug') String? get slug;
/// Create a copy of WriteResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WriteResponseCopyWith<WriteResponse> get copyWith => _$WriteResponseCopyWithImpl<WriteResponse>(this as WriteResponse, _$identity);

  /// Serializes this WriteResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WriteResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.url, url) || other.url == url)&&(identical(other.version, version) || other.version == version)&&(identical(other.unchanged, unchanged) || other.unchanged == unchanged)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.sanitizerV, sanitizerV) || other.sanitizerV == sanitizerV)&&(identical(other.modified, modified) || other.modified == modified)&&const DeepCollectionEquality().equals(other.stripped, stripped)&&const DeepCollectionEquality().equals(other.willNotRender, willNotRender)&&(identical(other.scriptProfile, scriptProfile) || other.scriptProfile == scriptProfile)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&const DeepCollectionEquality().equals(other.tags, tags)&&(identical(other.sourceSha256, sourceSha256) || other.sourceSha256 == sourceSha256)&&(identical(other.publishedVersion, publishedVersion) || other.publishedVersion == publishedVersion)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,url,version,unchanged,sizeBytes,sanitizerV,modified,const DeepCollectionEquality().hash(stripped),const DeepCollectionEquality().hash(willNotRender),scriptProfile,visibility,const DeepCollectionEquality().hash(tags),sourceSha256,publishedVersion,title,description,slug);

@override
String toString() {
  return 'WriteResponse(publicId: $publicId, url: $url, version: $version, unchanged: $unchanged, sizeBytes: $sizeBytes, sanitizerV: $sanitizerV, modified: $modified, stripped: $stripped, willNotRender: $willNotRender, scriptProfile: $scriptProfile, visibility: $visibility, tags: $tags, sourceSha256: $sourceSha256, publishedVersion: $publishedVersion, title: $title, description: $description, slug: $slug)';
}


}

/// @nodoc
abstract mixin class $WriteResponseCopyWith<$Res>  {
  factory $WriteResponseCopyWith(WriteResponse value, $Res Function(WriteResponse) _then) = _$WriteResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'url') String url,@JsonKey(name: 'version') int version,@JsonKey(name: 'unchanged') bool unchanged,@JsonKey(name: 'size_bytes') int sizeBytes,@JsonKey(name: 'sanitizer_v') String sanitizerV,@JsonKey(name: 'modified') bool modified,@JsonKey(name: 'stripped') List<String> stripped,@JsonKey(name: 'will_not_render') List<String> willNotRender,@JsonKey(name: 'script_profile') String scriptProfile,@JsonKey(name: 'visibility') String visibility,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'source_sha256') String? sourceSha256,@JsonKey(name: 'published_version') int? publishedVersion,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug
});




}
/// @nodoc
class _$WriteResponseCopyWithImpl<$Res>
    implements $WriteResponseCopyWith<$Res> {
  _$WriteResponseCopyWithImpl(this._self, this._then);

  final WriteResponse _self;
  final $Res Function(WriteResponse) _then;

/// Create a copy of WriteResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? url = null,Object? version = null,Object? unchanged = null,Object? sizeBytes = null,Object? sanitizerV = null,Object? modified = null,Object? stripped = null,Object? willNotRender = null,Object? scriptProfile = null,Object? visibility = null,Object? tags = null,Object? sourceSha256 = freezed,Object? publishedVersion = freezed,Object? title = freezed,Object? description = freezed,Object? slug = freezed,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,unchanged: null == unchanged ? _self.unchanged : unchanged // ignore: cast_nullable_to_non_nullable
as bool,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sanitizerV: null == sanitizerV ? _self.sanitizerV : sanitizerV // ignore: cast_nullable_to_non_nullable
as String,modified: null == modified ? _self.modified : modified // ignore: cast_nullable_to_non_nullable
as bool,stripped: null == stripped ? _self.stripped : stripped // ignore: cast_nullable_to_non_nullable
as List<String>,willNotRender: null == willNotRender ? _self.willNotRender : willNotRender // ignore: cast_nullable_to_non_nullable
as List<String>,scriptProfile: null == scriptProfile ? _self.scriptProfile : scriptProfile // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,sourceSha256: freezed == sourceSha256 ? _self.sourceSha256 : sourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,publishedVersion: freezed == publishedVersion ? _self.publishedVersion : publishedVersion // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WriteResponse].
extension WriteResponsePatterns on WriteResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WriteResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WriteResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WriteResponse value)  $default,){
final _that = this;
switch (_that) {
case _WriteResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WriteResponse value)?  $default,){
final _that = this;
switch (_that) {
case _WriteResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'url')  String url, @JsonKey(name: 'version')  int version, @JsonKey(name: 'unchanged')  bool unchanged, @JsonKey(name: 'size_bytes')  int sizeBytes, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'modified')  bool modified, @JsonKey(name: 'stripped')  List<String> stripped, @JsonKey(name: 'will_not_render')  List<String> willNotRender, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'source_sha256')  String? sourceSha256, @JsonKey(name: 'published_version')  int? publishedVersion, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WriteResponse() when $default != null:
return $default(_that.publicId,_that.url,_that.version,_that.unchanged,_that.sizeBytes,_that.sanitizerV,_that.modified,_that.stripped,_that.willNotRender,_that.scriptProfile,_that.visibility,_that.tags,_that.sourceSha256,_that.publishedVersion,_that.title,_that.description,_that.slug);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'url')  String url, @JsonKey(name: 'version')  int version, @JsonKey(name: 'unchanged')  bool unchanged, @JsonKey(name: 'size_bytes')  int sizeBytes, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'modified')  bool modified, @JsonKey(name: 'stripped')  List<String> stripped, @JsonKey(name: 'will_not_render')  List<String> willNotRender, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'source_sha256')  String? sourceSha256, @JsonKey(name: 'published_version')  int? publishedVersion, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug)  $default,) {final _that = this;
switch (_that) {
case _WriteResponse():
return $default(_that.publicId,_that.url,_that.version,_that.unchanged,_that.sizeBytes,_that.sanitizerV,_that.modified,_that.stripped,_that.willNotRender,_that.scriptProfile,_that.visibility,_that.tags,_that.sourceSha256,_that.publishedVersion,_that.title,_that.description,_that.slug);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'public_id')  String publicId, @JsonKey(name: 'url')  String url, @JsonKey(name: 'version')  int version, @JsonKey(name: 'unchanged')  bool unchanged, @JsonKey(name: 'size_bytes')  int sizeBytes, @JsonKey(name: 'sanitizer_v')  String sanitizerV, @JsonKey(name: 'modified')  bool modified, @JsonKey(name: 'stripped')  List<String> stripped, @JsonKey(name: 'will_not_render')  List<String> willNotRender, @JsonKey(name: 'script_profile')  String scriptProfile, @JsonKey(name: 'visibility')  String visibility, @JsonKey(name: 'tags')  List<String> tags, @JsonKey(name: 'source_sha256')  String? sourceSha256, @JsonKey(name: 'published_version')  int? publishedVersion, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'slug')  String? slug)?  $default,) {final _that = this;
switch (_that) {
case _WriteResponse() when $default != null:
return $default(_that.publicId,_that.url,_that.version,_that.unchanged,_that.sizeBytes,_that.sanitizerV,_that.modified,_that.stripped,_that.willNotRender,_that.scriptProfile,_that.visibility,_that.tags,_that.sourceSha256,_that.publishedVersion,_that.title,_that.description,_that.slug);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WriteResponse implements WriteResponse {
  const _WriteResponse({@JsonKey(name: 'public_id') required this.publicId, @JsonKey(name: 'url') required this.url, @JsonKey(name: 'version') required this.version, @JsonKey(name: 'unchanged') required this.unchanged, @JsonKey(name: 'size_bytes') required this.sizeBytes, @JsonKey(name: 'sanitizer_v') required this.sanitizerV, @JsonKey(name: 'modified') required this.modified, @JsonKey(name: 'stripped') required final  List<String> stripped, @JsonKey(name: 'will_not_render') required final  List<String> willNotRender, @JsonKey(name: 'script_profile') required this.scriptProfile, @JsonKey(name: 'visibility') required this.visibility, @JsonKey(name: 'tags') required final  List<String> tags, @JsonKey(name: 'source_sha256') this.sourceSha256, @JsonKey(name: 'published_version') this.publishedVersion, @JsonKey(name: 'title') this.title, @JsonKey(name: 'description') this.description, @JsonKey(name: 'slug') this.slug}): _stripped = stripped,_willNotRender = willNotRender,_tags = tags;
  factory _WriteResponse.fromJson(Map<String, dynamic> json) => _$WriteResponseFromJson(json);

@override@JsonKey(name: 'public_id') final  String publicId;
@override@JsonKey(name: 'url') final  String url;
@override@JsonKey(name: 'version') final  int version;
@override@JsonKey(name: 'unchanged') final  bool unchanged;
@override@JsonKey(name: 'size_bytes') final  int sizeBytes;
@override@JsonKey(name: 'sanitizer_v') final  String sanitizerV;
@override@JsonKey(name: 'modified') final  bool modified;
 final  List<String> _stripped;
@override@JsonKey(name: 'stripped') List<String> get stripped {
  if (_stripped is EqualUnmodifiableListView) return _stripped;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stripped);
}

 final  List<String> _willNotRender;
@override@JsonKey(name: 'will_not_render') List<String> get willNotRender {
  if (_willNotRender is EqualUnmodifiableListView) return _willNotRender;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_willNotRender);
}

@override@JsonKey(name: 'script_profile') final  String scriptProfile;
@override@JsonKey(name: 'visibility') final  String visibility;
 final  List<String> _tags;
@override@JsonKey(name: 'tags') List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey(name: 'source_sha256') final  String? sourceSha256;
@override@JsonKey(name: 'published_version') final  int? publishedVersion;
@override@JsonKey(name: 'title') final  String? title;
@override@JsonKey(name: 'description') final  String? description;
@override@JsonKey(name: 'slug') final  String? slug;

/// Create a copy of WriteResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WriteResponseCopyWith<_WriteResponse> get copyWith => __$WriteResponseCopyWithImpl<_WriteResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WriteResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WriteResponse&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.url, url) || other.url == url)&&(identical(other.version, version) || other.version == version)&&(identical(other.unchanged, unchanged) || other.unchanged == unchanged)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.sanitizerV, sanitizerV) || other.sanitizerV == sanitizerV)&&(identical(other.modified, modified) || other.modified == modified)&&const DeepCollectionEquality().equals(other._stripped, _stripped)&&const DeepCollectionEquality().equals(other._willNotRender, _willNotRender)&&(identical(other.scriptProfile, scriptProfile) || other.scriptProfile == scriptProfile)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&const DeepCollectionEquality().equals(other._tags, _tags)&&(identical(other.sourceSha256, sourceSha256) || other.sourceSha256 == sourceSha256)&&(identical(other.publishedVersion, publishedVersion) || other.publishedVersion == publishedVersion)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.slug, slug) || other.slug == slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,url,version,unchanged,sizeBytes,sanitizerV,modified,const DeepCollectionEquality().hash(_stripped),const DeepCollectionEquality().hash(_willNotRender),scriptProfile,visibility,const DeepCollectionEquality().hash(_tags),sourceSha256,publishedVersion,title,description,slug);

@override
String toString() {
  return 'WriteResponse(publicId: $publicId, url: $url, version: $version, unchanged: $unchanged, sizeBytes: $sizeBytes, sanitizerV: $sanitizerV, modified: $modified, stripped: $stripped, willNotRender: $willNotRender, scriptProfile: $scriptProfile, visibility: $visibility, tags: $tags, sourceSha256: $sourceSha256, publishedVersion: $publishedVersion, title: $title, description: $description, slug: $slug)';
}


}

/// @nodoc
abstract mixin class _$WriteResponseCopyWith<$Res> implements $WriteResponseCopyWith<$Res> {
  factory _$WriteResponseCopyWith(_WriteResponse value, $Res Function(_WriteResponse) _then) = __$WriteResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'public_id') String publicId,@JsonKey(name: 'url') String url,@JsonKey(name: 'version') int version,@JsonKey(name: 'unchanged') bool unchanged,@JsonKey(name: 'size_bytes') int sizeBytes,@JsonKey(name: 'sanitizer_v') String sanitizerV,@JsonKey(name: 'modified') bool modified,@JsonKey(name: 'stripped') List<String> stripped,@JsonKey(name: 'will_not_render') List<String> willNotRender,@JsonKey(name: 'script_profile') String scriptProfile,@JsonKey(name: 'visibility') String visibility,@JsonKey(name: 'tags') List<String> tags,@JsonKey(name: 'source_sha256') String? sourceSha256,@JsonKey(name: 'published_version') int? publishedVersion,@JsonKey(name: 'title') String? title,@JsonKey(name: 'description') String? description,@JsonKey(name: 'slug') String? slug
});




}
/// @nodoc
class __$WriteResponseCopyWithImpl<$Res>
    implements _$WriteResponseCopyWith<$Res> {
  __$WriteResponseCopyWithImpl(this._self, this._then);

  final _WriteResponse _self;
  final $Res Function(_WriteResponse) _then;

/// Create a copy of WriteResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? url = null,Object? version = null,Object? unchanged = null,Object? sizeBytes = null,Object? sanitizerV = null,Object? modified = null,Object? stripped = null,Object? willNotRender = null,Object? scriptProfile = null,Object? visibility = null,Object? tags = null,Object? sourceSha256 = freezed,Object? publishedVersion = freezed,Object? title = freezed,Object? description = freezed,Object? slug = freezed,}) {
  return _then(_WriteResponse(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,unchanged: null == unchanged ? _self.unchanged : unchanged // ignore: cast_nullable_to_non_nullable
as bool,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sanitizerV: null == sanitizerV ? _self.sanitizerV : sanitizerV // ignore: cast_nullable_to_non_nullable
as String,modified: null == modified ? _self.modified : modified // ignore: cast_nullable_to_non_nullable
as bool,stripped: null == stripped ? _self._stripped : stripped // ignore: cast_nullable_to_non_nullable
as List<String>,willNotRender: null == willNotRender ? _self._willNotRender : willNotRender // ignore: cast_nullable_to_non_nullable
as List<String>,scriptProfile: null == scriptProfile ? _self.scriptProfile : scriptProfile // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,sourceSha256: freezed == sourceSha256 ? _self.sourceSha256 : sourceSha256 // ignore: cast_nullable_to_non_nullable
as String?,publishedVersion: freezed == publishedVersion ? _self.publishedVersion : publishedVersion // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
