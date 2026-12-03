// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'resolved_break.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ResolvedBreak {
  String get breakId;
  String get date;
  String get name;
  String get description;
  String get startTime;
  int get durationMinutes;
  String get color;

  /// True when this day has an exception (edit or delete).
  bool get hasException;

  /// Create a copy of ResolvedBreak
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ResolvedBreakCopyWith<ResolvedBreak> get copyWith =>
      _$ResolvedBreakCopyWithImpl<ResolvedBreak>(
          this as ResolvedBreak, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ResolvedBreak &&
            (identical(other.breakId, breakId) || other.breakId == breakId) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.durationMinutes, durationMinutes) ||
                other.durationMinutes == durationMinutes) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.hasException, hasException) ||
                other.hasException == hasException));
  }

  @override
  int get hashCode => Object.hash(runtimeType, breakId, date, name, description,
      startTime, durationMinutes, color, hasException);

  @override
  String toString() {
    return 'ResolvedBreak(breakId: $breakId, date: $date, name: $name, description: $description, startTime: $startTime, durationMinutes: $durationMinutes, color: $color, hasException: $hasException)';
  }
}

/// @nodoc
abstract mixin class $ResolvedBreakCopyWith<$Res> {
  factory $ResolvedBreakCopyWith(
          ResolvedBreak value, $Res Function(ResolvedBreak) _then) =
      _$ResolvedBreakCopyWithImpl;
  @useResult
  $Res call(
      {String breakId,
      String date,
      String name,
      String description,
      String startTime,
      int durationMinutes,
      String color,
      bool hasException});
}

/// @nodoc
class _$ResolvedBreakCopyWithImpl<$Res>
    implements $ResolvedBreakCopyWith<$Res> {
  _$ResolvedBreakCopyWithImpl(this._self, this._then);

  final ResolvedBreak _self;
  final $Res Function(ResolvedBreak) _then;

  /// Create a copy of ResolvedBreak
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? breakId = null,
    Object? date = null,
    Object? name = null,
    Object? description = null,
    Object? startTime = null,
    Object? durationMinutes = null,
    Object? color = null,
    Object? hasException = null,
  }) {
    return _then(_self.copyWith(
      breakId: null == breakId
          ? _self.breakId
          : breakId // ignore: cast_nullable_to_non_nullable
              as String,
      date: null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: null == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      durationMinutes: null == durationMinutes
          ? _self.durationMinutes
          : durationMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      color: null == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String,
      hasException: null == hasException
          ? _self.hasException
          : hasException // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [ResolvedBreak].
extension ResolvedBreakPatterns on ResolvedBreak {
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
    TResult Function(_ResolvedBreak value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ResolvedBreak() when $default != null:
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
    TResult Function(_ResolvedBreak value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ResolvedBreak():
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
    TResult? Function(_ResolvedBreak value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ResolvedBreak() when $default != null:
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
            String breakId,
            String date,
            String name,
            String description,
            String startTime,
            int durationMinutes,
            String color,
            bool hasException)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ResolvedBreak() when $default != null:
        return $default(
            _that.breakId,
            _that.date,
            _that.name,
            _that.description,
            _that.startTime,
            _that.durationMinutes,
            _that.color,
            _that.hasException);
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
            String breakId,
            String date,
            String name,
            String description,
            String startTime,
            int durationMinutes,
            String color,
            bool hasException)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ResolvedBreak():
        return $default(
            _that.breakId,
            _that.date,
            _that.name,
            _that.description,
            _that.startTime,
            _that.durationMinutes,
            _that.color,
            _that.hasException);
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
            String breakId,
            String date,
            String name,
            String description,
            String startTime,
            int durationMinutes,
            String color,
            bool hasException)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ResolvedBreak() when $default != null:
        return $default(
            _that.breakId,
            _that.date,
            _that.name,
            _that.description,
            _that.startTime,
            _that.durationMinutes,
            _that.color,
            _that.hasException);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ResolvedBreak implements ResolvedBreak {
  const _ResolvedBreak(
      {required this.breakId,
      required this.date,
      required this.name,
      required this.description,
      required this.startTime,
      required this.durationMinutes,
      required this.color,
      this.hasException = false});

  @override
  final String breakId;
  @override
  final String date;
  @override
  final String name;
  @override
  final String description;
  @override
  final String startTime;
  @override
  final int durationMinutes;
  @override
  final String color;

  /// True when this day has an exception (edit or delete).
  @override
  @JsonKey()
  final bool hasException;

  /// Create a copy of ResolvedBreak
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ResolvedBreakCopyWith<_ResolvedBreak> get copyWith =>
      __$ResolvedBreakCopyWithImpl<_ResolvedBreak>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ResolvedBreak &&
            (identical(other.breakId, breakId) || other.breakId == breakId) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.durationMinutes, durationMinutes) ||
                other.durationMinutes == durationMinutes) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.hasException, hasException) ||
                other.hasException == hasException));
  }

  @override
  int get hashCode => Object.hash(runtimeType, breakId, date, name, description,
      startTime, durationMinutes, color, hasException);

  @override
  String toString() {
    return 'ResolvedBreak(breakId: $breakId, date: $date, name: $name, description: $description, startTime: $startTime, durationMinutes: $durationMinutes, color: $color, hasException: $hasException)';
  }
}

/// @nodoc
abstract mixin class _$ResolvedBreakCopyWith<$Res>
    implements $ResolvedBreakCopyWith<$Res> {
  factory _$ResolvedBreakCopyWith(
          _ResolvedBreak value, $Res Function(_ResolvedBreak) _then) =
      __$ResolvedBreakCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String breakId,
      String date,
      String name,
      String description,
      String startTime,
      int durationMinutes,
      String color,
      bool hasException});
}

/// @nodoc
class __$ResolvedBreakCopyWithImpl<$Res>
    implements _$ResolvedBreakCopyWith<$Res> {
  __$ResolvedBreakCopyWithImpl(this._self, this._then);

  final _ResolvedBreak _self;
  final $Res Function(_ResolvedBreak) _then;

  /// Create a copy of ResolvedBreak
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? breakId = null,
    Object? date = null,
    Object? name = null,
    Object? description = null,
    Object? startTime = null,
    Object? durationMinutes = null,
    Object? color = null,
    Object? hasException = null,
  }) {
    return _then(_ResolvedBreak(
      breakId: null == breakId
          ? _self.breakId
          : breakId // ignore: cast_nullable_to_non_nullable
              as String,
      date: null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: null == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      durationMinutes: null == durationMinutes
          ? _self.durationMinutes
          : durationMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      color: null == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String,
      hasException: null == hasException
          ? _self.hasException
          : hasException // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
