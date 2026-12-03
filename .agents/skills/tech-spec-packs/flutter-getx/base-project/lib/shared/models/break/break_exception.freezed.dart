// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'break_exception.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BreakException {
  String get id;
  String get breakId;

  /// YYYY-MM-DD
  String get date;
  bool get deleted;
  String? get name;
  String? get description;
  String? get startTime;
  int? get durationMinutes;
  String? get color;
  DateTime get updatedAt;

  /// Create a copy of BreakException
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BreakExceptionCopyWith<BreakException> get copyWith =>
      _$BreakExceptionCopyWithImpl<BreakException>(
          this as BreakException, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BreakException &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.breakId, breakId) || other.breakId == breakId) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.deleted, deleted) || other.deleted == deleted) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.durationMinutes, durationMinutes) ||
                other.durationMinutes == durationMinutes) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, breakId, date, deleted, name,
      description, startTime, durationMinutes, color, updatedAt);

  @override
  String toString() {
    return 'BreakException(id: $id, breakId: $breakId, date: $date, deleted: $deleted, name: $name, description: $description, startTime: $startTime, durationMinutes: $durationMinutes, color: $color, updatedAt: $updatedAt)';
  }
}

/// @nodoc
abstract mixin class $BreakExceptionCopyWith<$Res> {
  factory $BreakExceptionCopyWith(
          BreakException value, $Res Function(BreakException) _then) =
      _$BreakExceptionCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String breakId,
      String date,
      bool deleted,
      String? name,
      String? description,
      String? startTime,
      int? durationMinutes,
      String? color,
      DateTime updatedAt});
}

/// @nodoc
class _$BreakExceptionCopyWithImpl<$Res>
    implements $BreakExceptionCopyWith<$Res> {
  _$BreakExceptionCopyWithImpl(this._self, this._then);

  final BreakException _self;
  final $Res Function(BreakException) _then;

  /// Create a copy of BreakException
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? breakId = null,
    Object? date = null,
    Object? deleted = null,
    Object? name = freezed,
    Object? description = freezed,
    Object? startTime = freezed,
    Object? durationMinutes = freezed,
    Object? color = freezed,
    Object? updatedAt = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      breakId: null == breakId
          ? _self.breakId
          : breakId // ignore: cast_nullable_to_non_nullable
              as String,
      date: null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      deleted: null == deleted
          ? _self.deleted
          : deleted // ignore: cast_nullable_to_non_nullable
              as bool,
      name: freezed == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String?,
      durationMinutes: freezed == durationMinutes
          ? _self.durationMinutes
          : durationMinutes // ignore: cast_nullable_to_non_nullable
              as int?,
      color: freezed == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// Adds pattern-matching-related methods to [BreakException].
extension BreakExceptionPatterns on BreakException {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_BreakException value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BreakException() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_BreakException value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BreakException():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_BreakException value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BreakException() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String id,
            String breakId,
            String date,
            bool deleted,
            String? name,
            String? description,
            String? startTime,
            int? durationMinutes,
            String? color,
            DateTime updatedAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BreakException() when $default != null:
        return $default(
            _that.id,
            _that.breakId,
            _that.date,
            _that.deleted,
            _that.name,
            _that.description,
            _that.startTime,
            _that.durationMinutes,
            _that.color,
            _that.updatedAt);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String id,
            String breakId,
            String date,
            bool deleted,
            String? name,
            String? description,
            String? startTime,
            int? durationMinutes,
            String? color,
            DateTime updatedAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BreakException():
        return $default(
            _that.id,
            _that.breakId,
            _that.date,
            _that.deleted,
            _that.name,
            _that.description,
            _that.startTime,
            _that.durationMinutes,
            _that.color,
            _that.updatedAt);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String id,
            String breakId,
            String date,
            bool deleted,
            String? name,
            String? description,
            String? startTime,
            int? durationMinutes,
            String? color,
            DateTime updatedAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BreakException() when $default != null:
        return $default(
            _that.id,
            _that.breakId,
            _that.date,
            _that.deleted,
            _that.name,
            _that.description,
            _that.startTime,
            _that.durationMinutes,
            _that.color,
            _that.updatedAt);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _BreakException implements BreakException {
  const _BreakException(
      {required this.id,
      required this.breakId,
      required this.date,
      this.deleted = false,
      this.name,
      this.description,
      this.startTime,
      this.durationMinutes,
      this.color,
      required this.updatedAt});

  @override
  final String id;
  @override
  final String breakId;

  /// YYYY-MM-DD
  @override
  final String date;
  @override
  @JsonKey()
  final bool deleted;
  @override
  final String? name;
  @override
  final String? description;
  @override
  final String? startTime;
  @override
  final int? durationMinutes;
  @override
  final String? color;
  @override
  final DateTime updatedAt;

  /// Create a copy of BreakException
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BreakExceptionCopyWith<_BreakException> get copyWith =>
      __$BreakExceptionCopyWithImpl<_BreakException>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BreakException &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.breakId, breakId) || other.breakId == breakId) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.deleted, deleted) || other.deleted == deleted) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.durationMinutes, durationMinutes) ||
                other.durationMinutes == durationMinutes) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, breakId, date, deleted, name,
      description, startTime, durationMinutes, color, updatedAt);

  @override
  String toString() {
    return 'BreakException(id: $id, breakId: $breakId, date: $date, deleted: $deleted, name: $name, description: $description, startTime: $startTime, durationMinutes: $durationMinutes, color: $color, updatedAt: $updatedAt)';
  }
}

/// @nodoc
abstract mixin class _$BreakExceptionCopyWith<$Res>
    implements $BreakExceptionCopyWith<$Res> {
  factory _$BreakExceptionCopyWith(
          _BreakException value, $Res Function(_BreakException) _then) =
      __$BreakExceptionCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String breakId,
      String date,
      bool deleted,
      String? name,
      String? description,
      String? startTime,
      int? durationMinutes,
      String? color,
      DateTime updatedAt});
}

/// @nodoc
class __$BreakExceptionCopyWithImpl<$Res>
    implements _$BreakExceptionCopyWith<$Res> {
  __$BreakExceptionCopyWithImpl(this._self, this._then);

  final _BreakException _self;
  final $Res Function(_BreakException) _then;

  /// Create a copy of BreakException
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? breakId = null,
    Object? date = null,
    Object? deleted = null,
    Object? name = freezed,
    Object? description = freezed,
    Object? startTime = freezed,
    Object? durationMinutes = freezed,
    Object? color = freezed,
    Object? updatedAt = null,
  }) {
    return _then(_BreakException(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      breakId: null == breakId
          ? _self.breakId
          : breakId // ignore: cast_nullable_to_non_nullable
              as String,
      date: null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      deleted: null == deleted
          ? _self.deleted
          : deleted // ignore: cast_nullable_to_non_nullable
              as bool,
      name: freezed == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String?,
      durationMinutes: freezed == durationMinutes
          ? _self.durationMinutes
          : durationMinutes // ignore: cast_nullable_to_non_nullable
              as int?,
      color: freezed == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

// dart format on
