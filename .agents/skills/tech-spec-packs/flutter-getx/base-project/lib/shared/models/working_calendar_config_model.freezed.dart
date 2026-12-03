// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'working_calendar_config_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkingCalendarConfigModel {
  String get id;
  String? get userId;
  List<int> get workingDays;
  String get dayStartTime;
  String get dayEndTime;
  int get breakBetweenTasksMinutes;
  int get defaultTaskEstimatedMinutes;
  int get defaultSubGoalEstimatedDays;
  SoundMode get soundMode;
  bool get notificationsEnabled;

  /// When false, tasks/sub-goals on the same day cannot share overlapping time.
  bool get allowTimeOverlap;
  DateTime get updatedAt;
  bool get isDirty;

  /// Create a copy of WorkingCalendarConfigModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $WorkingCalendarConfigModelCopyWith<WorkingCalendarConfigModel>
      get copyWith =>
          _$WorkingCalendarConfigModelCopyWithImpl<WorkingCalendarConfigModel>(
              this as WorkingCalendarConfigModel, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is WorkingCalendarConfigModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            const DeepCollectionEquality()
                .equals(other.workingDays, workingDays) &&
            (identical(other.dayStartTime, dayStartTime) ||
                other.dayStartTime == dayStartTime) &&
            (identical(other.dayEndTime, dayEndTime) ||
                other.dayEndTime == dayEndTime) &&
            (identical(
                    other.breakBetweenTasksMinutes, breakBetweenTasksMinutes) ||
                other.breakBetweenTasksMinutes == breakBetweenTasksMinutes) &&
            (identical(other.defaultTaskEstimatedMinutes,
                    defaultTaskEstimatedMinutes) ||
                other.defaultTaskEstimatedMinutes ==
                    defaultTaskEstimatedMinutes) &&
            (identical(other.defaultSubGoalEstimatedDays,
                    defaultSubGoalEstimatedDays) ||
                other.defaultSubGoalEstimatedDays ==
                    defaultSubGoalEstimatedDays) &&
            (identical(other.soundMode, soundMode) ||
                other.soundMode == soundMode) &&
            (identical(other.notificationsEnabled, notificationsEnabled) ||
                other.notificationsEnabled == notificationsEnabled) &&
            (identical(other.allowTimeOverlap, allowTimeOverlap) ||
                other.allowTimeOverlap == allowTimeOverlap) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.isDirty, isDirty) || other.isDirty == isDirty));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      userId,
      const DeepCollectionEquality().hash(workingDays),
      dayStartTime,
      dayEndTime,
      breakBetweenTasksMinutes,
      defaultTaskEstimatedMinutes,
      defaultSubGoalEstimatedDays,
      soundMode,
      notificationsEnabled,
      allowTimeOverlap,
      updatedAt,
      isDirty);

  @override
  String toString() {
    return 'WorkingCalendarConfigModel(id: $id, userId: $userId, workingDays: $workingDays, dayStartTime: $dayStartTime, dayEndTime: $dayEndTime, breakBetweenTasksMinutes: $breakBetweenTasksMinutes, defaultTaskEstimatedMinutes: $defaultTaskEstimatedMinutes, defaultSubGoalEstimatedDays: $defaultSubGoalEstimatedDays, soundMode: $soundMode, notificationsEnabled: $notificationsEnabled, allowTimeOverlap: $allowTimeOverlap, updatedAt: $updatedAt, isDirty: $isDirty)';
  }
}

/// @nodoc
abstract mixin class $WorkingCalendarConfigModelCopyWith<$Res> {
  factory $WorkingCalendarConfigModelCopyWith(WorkingCalendarConfigModel value,
          $Res Function(WorkingCalendarConfigModel) _then) =
      _$WorkingCalendarConfigModelCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String? userId,
      List<int> workingDays,
      String dayStartTime,
      String dayEndTime,
      int breakBetweenTasksMinutes,
      int defaultTaskEstimatedMinutes,
      int defaultSubGoalEstimatedDays,
      SoundMode soundMode,
      bool notificationsEnabled,
      bool allowTimeOverlap,
      DateTime updatedAt,
      bool isDirty});
}

/// @nodoc
class _$WorkingCalendarConfigModelCopyWithImpl<$Res>
    implements $WorkingCalendarConfigModelCopyWith<$Res> {
  _$WorkingCalendarConfigModelCopyWithImpl(this._self, this._then);

  final WorkingCalendarConfigModel _self;
  final $Res Function(WorkingCalendarConfigModel) _then;

  /// Create a copy of WorkingCalendarConfigModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = freezed,
    Object? workingDays = null,
    Object? dayStartTime = null,
    Object? dayEndTime = null,
    Object? breakBetweenTasksMinutes = null,
    Object? defaultTaskEstimatedMinutes = null,
    Object? defaultSubGoalEstimatedDays = null,
    Object? soundMode = null,
    Object? notificationsEnabled = null,
    Object? allowTimeOverlap = null,
    Object? updatedAt = null,
    Object? isDirty = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: freezed == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String?,
      workingDays: null == workingDays
          ? _self.workingDays
          : workingDays // ignore: cast_nullable_to_non_nullable
              as List<int>,
      dayStartTime: null == dayStartTime
          ? _self.dayStartTime
          : dayStartTime // ignore: cast_nullable_to_non_nullable
              as String,
      dayEndTime: null == dayEndTime
          ? _self.dayEndTime
          : dayEndTime // ignore: cast_nullable_to_non_nullable
              as String,
      breakBetweenTasksMinutes: null == breakBetweenTasksMinutes
          ? _self.breakBetweenTasksMinutes
          : breakBetweenTasksMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      defaultTaskEstimatedMinutes: null == defaultTaskEstimatedMinutes
          ? _self.defaultTaskEstimatedMinutes
          : defaultTaskEstimatedMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      defaultSubGoalEstimatedDays: null == defaultSubGoalEstimatedDays
          ? _self.defaultSubGoalEstimatedDays
          : defaultSubGoalEstimatedDays // ignore: cast_nullable_to_non_nullable
              as int,
      soundMode: null == soundMode
          ? _self.soundMode
          : soundMode // ignore: cast_nullable_to_non_nullable
              as SoundMode,
      notificationsEnabled: null == notificationsEnabled
          ? _self.notificationsEnabled
          : notificationsEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      allowTimeOverlap: null == allowTimeOverlap
          ? _self.allowTimeOverlap
          : allowTimeOverlap // ignore: cast_nullable_to_non_nullable
              as bool,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isDirty: null == isDirty
          ? _self.isDirty
          : isDirty // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [WorkingCalendarConfigModel].
extension WorkingCalendarConfigModelPatterns on WorkingCalendarConfigModel {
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
    TResult Function(_WorkingCalendarConfigModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WorkingCalendarConfigModel() when $default != null:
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
    TResult Function(_WorkingCalendarConfigModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WorkingCalendarConfigModel():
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
    TResult? Function(_WorkingCalendarConfigModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WorkingCalendarConfigModel() when $default != null:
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
            String? userId,
            List<int> workingDays,
            String dayStartTime,
            String dayEndTime,
            int breakBetweenTasksMinutes,
            int defaultTaskEstimatedMinutes,
            int defaultSubGoalEstimatedDays,
            SoundMode soundMode,
            bool notificationsEnabled,
            bool allowTimeOverlap,
            DateTime updatedAt,
            bool isDirty)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WorkingCalendarConfigModel() when $default != null:
        return $default(
            _that.id,
            _that.userId,
            _that.workingDays,
            _that.dayStartTime,
            _that.dayEndTime,
            _that.breakBetweenTasksMinutes,
            _that.defaultTaskEstimatedMinutes,
            _that.defaultSubGoalEstimatedDays,
            _that.soundMode,
            _that.notificationsEnabled,
            _that.allowTimeOverlap,
            _that.updatedAt,
            _that.isDirty);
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
            String? userId,
            List<int> workingDays,
            String dayStartTime,
            String dayEndTime,
            int breakBetweenTasksMinutes,
            int defaultTaskEstimatedMinutes,
            int defaultSubGoalEstimatedDays,
            SoundMode soundMode,
            bool notificationsEnabled,
            bool allowTimeOverlap,
            DateTime updatedAt,
            bool isDirty)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WorkingCalendarConfigModel():
        return $default(
            _that.id,
            _that.userId,
            _that.workingDays,
            _that.dayStartTime,
            _that.dayEndTime,
            _that.breakBetweenTasksMinutes,
            _that.defaultTaskEstimatedMinutes,
            _that.defaultSubGoalEstimatedDays,
            _that.soundMode,
            _that.notificationsEnabled,
            _that.allowTimeOverlap,
            _that.updatedAt,
            _that.isDirty);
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
            String? userId,
            List<int> workingDays,
            String dayStartTime,
            String dayEndTime,
            int breakBetweenTasksMinutes,
            int defaultTaskEstimatedMinutes,
            int defaultSubGoalEstimatedDays,
            SoundMode soundMode,
            bool notificationsEnabled,
            bool allowTimeOverlap,
            DateTime updatedAt,
            bool isDirty)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WorkingCalendarConfigModel() when $default != null:
        return $default(
            _that.id,
            _that.userId,
            _that.workingDays,
            _that.dayStartTime,
            _that.dayEndTime,
            _that.breakBetweenTasksMinutes,
            _that.defaultTaskEstimatedMinutes,
            _that.defaultSubGoalEstimatedDays,
            _that.soundMode,
            _that.notificationsEnabled,
            _that.allowTimeOverlap,
            _that.updatedAt,
            _that.isDirty);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _WorkingCalendarConfigModel implements WorkingCalendarConfigModel {
  const _WorkingCalendarConfigModel(
      {required this.id,
      this.userId,
      final List<int> workingDays = const [1, 2, 3, 4, 5],
      this.dayStartTime = '08:00',
      this.dayEndTime = '23:00',
      this.breakBetweenTasksMinutes = 15,
      this.defaultTaskEstimatedMinutes = 45,
      this.defaultSubGoalEstimatedDays = 2,
      this.soundMode = SoundMode.sound,
      this.notificationsEnabled = true,
      this.allowTimeOverlap = true,
      required this.updatedAt,
      this.isDirty = true})
      : _workingDays = workingDays;

  @override
  final String id;
  @override
  final String? userId;
  final List<int> _workingDays;
  @override
  @JsonKey()
  List<int> get workingDays {
    if (_workingDays is EqualUnmodifiableListView) return _workingDays;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_workingDays);
  }

  @override
  @JsonKey()
  final String dayStartTime;
  @override
  @JsonKey()
  final String dayEndTime;
  @override
  @JsonKey()
  final int breakBetweenTasksMinutes;
  @override
  @JsonKey()
  final int defaultTaskEstimatedMinutes;
  @override
  @JsonKey()
  final int defaultSubGoalEstimatedDays;
  @override
  @JsonKey()
  final SoundMode soundMode;
  @override
  @JsonKey()
  final bool notificationsEnabled;

  /// When false, tasks/sub-goals on the same day cannot share overlapping time.
  @override
  @JsonKey()
  final bool allowTimeOverlap;
  @override
  final DateTime updatedAt;
  @override
  @JsonKey()
  final bool isDirty;

  /// Create a copy of WorkingCalendarConfigModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$WorkingCalendarConfigModelCopyWith<_WorkingCalendarConfigModel>
      get copyWith => __$WorkingCalendarConfigModelCopyWithImpl<
          _WorkingCalendarConfigModel>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _WorkingCalendarConfigModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            const DeepCollectionEquality()
                .equals(other._workingDays, _workingDays) &&
            (identical(other.dayStartTime, dayStartTime) ||
                other.dayStartTime == dayStartTime) &&
            (identical(other.dayEndTime, dayEndTime) ||
                other.dayEndTime == dayEndTime) &&
            (identical(
                    other.breakBetweenTasksMinutes, breakBetweenTasksMinutes) ||
                other.breakBetweenTasksMinutes == breakBetweenTasksMinutes) &&
            (identical(other.defaultTaskEstimatedMinutes,
                    defaultTaskEstimatedMinutes) ||
                other.defaultTaskEstimatedMinutes ==
                    defaultTaskEstimatedMinutes) &&
            (identical(other.defaultSubGoalEstimatedDays,
                    defaultSubGoalEstimatedDays) ||
                other.defaultSubGoalEstimatedDays ==
                    defaultSubGoalEstimatedDays) &&
            (identical(other.soundMode, soundMode) ||
                other.soundMode == soundMode) &&
            (identical(other.notificationsEnabled, notificationsEnabled) ||
                other.notificationsEnabled == notificationsEnabled) &&
            (identical(other.allowTimeOverlap, allowTimeOverlap) ||
                other.allowTimeOverlap == allowTimeOverlap) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.isDirty, isDirty) || other.isDirty == isDirty));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      userId,
      const DeepCollectionEquality().hash(_workingDays),
      dayStartTime,
      dayEndTime,
      breakBetweenTasksMinutes,
      defaultTaskEstimatedMinutes,
      defaultSubGoalEstimatedDays,
      soundMode,
      notificationsEnabled,
      allowTimeOverlap,
      updatedAt,
      isDirty);

  @override
  String toString() {
    return 'WorkingCalendarConfigModel(id: $id, userId: $userId, workingDays: $workingDays, dayStartTime: $dayStartTime, dayEndTime: $dayEndTime, breakBetweenTasksMinutes: $breakBetweenTasksMinutes, defaultTaskEstimatedMinutes: $defaultTaskEstimatedMinutes, defaultSubGoalEstimatedDays: $defaultSubGoalEstimatedDays, soundMode: $soundMode, notificationsEnabled: $notificationsEnabled, allowTimeOverlap: $allowTimeOverlap, updatedAt: $updatedAt, isDirty: $isDirty)';
  }
}

/// @nodoc
abstract mixin class _$WorkingCalendarConfigModelCopyWith<$Res>
    implements $WorkingCalendarConfigModelCopyWith<$Res> {
  factory _$WorkingCalendarConfigModelCopyWith(
          _WorkingCalendarConfigModel value,
          $Res Function(_WorkingCalendarConfigModel) _then) =
      __$WorkingCalendarConfigModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String? userId,
      List<int> workingDays,
      String dayStartTime,
      String dayEndTime,
      int breakBetweenTasksMinutes,
      int defaultTaskEstimatedMinutes,
      int defaultSubGoalEstimatedDays,
      SoundMode soundMode,
      bool notificationsEnabled,
      bool allowTimeOverlap,
      DateTime updatedAt,
      bool isDirty});
}

/// @nodoc
class __$WorkingCalendarConfigModelCopyWithImpl<$Res>
    implements _$WorkingCalendarConfigModelCopyWith<$Res> {
  __$WorkingCalendarConfigModelCopyWithImpl(this._self, this._then);

  final _WorkingCalendarConfigModel _self;
  final $Res Function(_WorkingCalendarConfigModel) _then;

  /// Create a copy of WorkingCalendarConfigModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? userId = freezed,
    Object? workingDays = null,
    Object? dayStartTime = null,
    Object? dayEndTime = null,
    Object? breakBetweenTasksMinutes = null,
    Object? defaultTaskEstimatedMinutes = null,
    Object? defaultSubGoalEstimatedDays = null,
    Object? soundMode = null,
    Object? notificationsEnabled = null,
    Object? allowTimeOverlap = null,
    Object? updatedAt = null,
    Object? isDirty = null,
  }) {
    return _then(_WorkingCalendarConfigModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: freezed == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String?,
      workingDays: null == workingDays
          ? _self._workingDays
          : workingDays // ignore: cast_nullable_to_non_nullable
              as List<int>,
      dayStartTime: null == dayStartTime
          ? _self.dayStartTime
          : dayStartTime // ignore: cast_nullable_to_non_nullable
              as String,
      dayEndTime: null == dayEndTime
          ? _self.dayEndTime
          : dayEndTime // ignore: cast_nullable_to_non_nullable
              as String,
      breakBetweenTasksMinutes: null == breakBetweenTasksMinutes
          ? _self.breakBetweenTasksMinutes
          : breakBetweenTasksMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      defaultTaskEstimatedMinutes: null == defaultTaskEstimatedMinutes
          ? _self.defaultTaskEstimatedMinutes
          : defaultTaskEstimatedMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      defaultSubGoalEstimatedDays: null == defaultSubGoalEstimatedDays
          ? _self.defaultSubGoalEstimatedDays
          : defaultSubGoalEstimatedDays // ignore: cast_nullable_to_non_nullable
              as int,
      soundMode: null == soundMode
          ? _self.soundMode
          : soundMode // ignore: cast_nullable_to_non_nullable
              as SoundMode,
      notificationsEnabled: null == notificationsEnabled
          ? _self.notificationsEnabled
          : notificationsEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      allowTimeOverlap: null == allowTimeOverlap
          ? _self.allowTimeOverlap
          : allowTimeOverlap // ignore: cast_nullable_to_non_nullable
              as bool,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isDirty: null == isDirty
          ? _self.isDirty
          : isDirty // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
