// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'goal_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GoalModel {
  String get id;
  String? get userId;
  String get name;
  String get description;
  GoalStatus get status;
  EstimationType get estimationType;
  int? get estimatedDays;
  int? get estimatedHours;
  int? get estimatedMinutes;
  String? get startDate;
  String? get endDate;

  /// Clock time on [startDate], e.g. `08:00` (matches default day start).
  String get startTime;

  /// Clock time on [endDate], e.g. `23:00` (matches default day end).
  String get endTime;
  String get color;
  String get category;
  DateTime get createdAt;
  DateTime get updatedAt;
  bool get isDirty;

  /// True while the user is structuring the plan before Create schedule.
  bool get isDrafting;

  /// Singleton container for standalone day-scoped tasks/sub-goals.
  bool get isDaily;

  /// Create a copy of GoalModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GoalModelCopyWith<GoalModel> get copyWith =>
      _$GoalModelCopyWithImpl<GoalModel>(this as GoalModel, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GoalModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.estimationType, estimationType) ||
                other.estimationType == estimationType) &&
            (identical(other.estimatedDays, estimatedDays) ||
                other.estimatedDays == estimatedDays) &&
            (identical(other.estimatedHours, estimatedHours) ||
                other.estimatedHours == estimatedHours) &&
            (identical(other.estimatedMinutes, estimatedMinutes) ||
                other.estimatedMinutes == estimatedMinutes) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.isDirty, isDirty) || other.isDirty == isDirty) &&
            (identical(other.isDrafting, isDrafting) ||
                other.isDrafting == isDrafting) &&
            (identical(other.isDaily, isDaily) || other.isDaily == isDaily));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        userId,
        name,
        description,
        status,
        estimationType,
        estimatedDays,
        estimatedHours,
        estimatedMinutes,
        startDate,
        endDate,
        startTime,
        endTime,
        color,
        category,
        createdAt,
        updatedAt,
        isDirty,
        isDrafting,
        isDaily
      ]);

  @override
  String toString() {
    return 'GoalModel(id: $id, userId: $userId, name: $name, description: $description, status: $status, estimationType: $estimationType, estimatedDays: $estimatedDays, estimatedHours: $estimatedHours, estimatedMinutes: $estimatedMinutes, startDate: $startDate, endDate: $endDate, startTime: $startTime, endTime: $endTime, color: $color, category: $category, createdAt: $createdAt, updatedAt: $updatedAt, isDirty: $isDirty, isDrafting: $isDrafting, isDaily: $isDaily)';
  }
}

/// @nodoc
abstract mixin class $GoalModelCopyWith<$Res> {
  factory $GoalModelCopyWith(GoalModel value, $Res Function(GoalModel) _then) =
      _$GoalModelCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String? userId,
      String name,
      String description,
      GoalStatus status,
      EstimationType estimationType,
      int? estimatedDays,
      int? estimatedHours,
      int? estimatedMinutes,
      String? startDate,
      String? endDate,
      String startTime,
      String endTime,
      String color,
      String category,
      DateTime createdAt,
      DateTime updatedAt,
      bool isDirty,
      bool isDrafting,
      bool isDaily});
}

/// @nodoc
class _$GoalModelCopyWithImpl<$Res> implements $GoalModelCopyWith<$Res> {
  _$GoalModelCopyWithImpl(this._self, this._then);

  final GoalModel _self;
  final $Res Function(GoalModel) _then;

  /// Create a copy of GoalModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = freezed,
    Object? name = null,
    Object? description = null,
    Object? status = null,
    Object? estimationType = null,
    Object? estimatedDays = freezed,
    Object? estimatedHours = freezed,
    Object? estimatedMinutes = freezed,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? startTime = null,
    Object? endTime = null,
    Object? color = null,
    Object? category = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? isDirty = null,
    Object? isDrafting = null,
    Object? isDaily = null,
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
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as GoalStatus,
      estimationType: null == estimationType
          ? _self.estimationType
          : estimationType // ignore: cast_nullable_to_non_nullable
              as EstimationType,
      estimatedDays: freezed == estimatedDays
          ? _self.estimatedDays
          : estimatedDays // ignore: cast_nullable_to_non_nullable
              as int?,
      estimatedHours: freezed == estimatedHours
          ? _self.estimatedHours
          : estimatedHours // ignore: cast_nullable_to_non_nullable
              as int?,
      estimatedMinutes: freezed == estimatedMinutes
          ? _self.estimatedMinutes
          : estimatedMinutes // ignore: cast_nullable_to_non_nullable
              as int?,
      startDate: freezed == startDate
          ? _self.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as String?,
      endDate: freezed == endDate
          ? _self.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as String?,
      startTime: null == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      endTime: null == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String,
      color: null == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isDirty: null == isDirty
          ? _self.isDirty
          : isDirty // ignore: cast_nullable_to_non_nullable
              as bool,
      isDrafting: null == isDrafting
          ? _self.isDrafting
          : isDrafting // ignore: cast_nullable_to_non_nullable
              as bool,
      isDaily: null == isDaily
          ? _self.isDaily
          : isDaily // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [GoalModel].
extension GoalModelPatterns on GoalModel {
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
    TResult Function(_GoalModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GoalModel() when $default != null:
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
    TResult Function(_GoalModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GoalModel():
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
    TResult? Function(_GoalModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GoalModel() when $default != null:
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
            String name,
            String description,
            GoalStatus status,
            EstimationType estimationType,
            int? estimatedDays,
            int? estimatedHours,
            int? estimatedMinutes,
            String? startDate,
            String? endDate,
            String startTime,
            String endTime,
            String color,
            String category,
            DateTime createdAt,
            DateTime updatedAt,
            bool isDirty,
            bool isDrafting,
            bool isDaily)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GoalModel() when $default != null:
        return $default(
            _that.id,
            _that.userId,
            _that.name,
            _that.description,
            _that.status,
            _that.estimationType,
            _that.estimatedDays,
            _that.estimatedHours,
            _that.estimatedMinutes,
            _that.startDate,
            _that.endDate,
            _that.startTime,
            _that.endTime,
            _that.color,
            _that.category,
            _that.createdAt,
            _that.updatedAt,
            _that.isDirty,
            _that.isDrafting,
            _that.isDaily);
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
            String name,
            String description,
            GoalStatus status,
            EstimationType estimationType,
            int? estimatedDays,
            int? estimatedHours,
            int? estimatedMinutes,
            String? startDate,
            String? endDate,
            String startTime,
            String endTime,
            String color,
            String category,
            DateTime createdAt,
            DateTime updatedAt,
            bool isDirty,
            bool isDrafting,
            bool isDaily)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GoalModel():
        return $default(
            _that.id,
            _that.userId,
            _that.name,
            _that.description,
            _that.status,
            _that.estimationType,
            _that.estimatedDays,
            _that.estimatedHours,
            _that.estimatedMinutes,
            _that.startDate,
            _that.endDate,
            _that.startTime,
            _that.endTime,
            _that.color,
            _that.category,
            _that.createdAt,
            _that.updatedAt,
            _that.isDirty,
            _that.isDrafting,
            _that.isDaily);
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
            String name,
            String description,
            GoalStatus status,
            EstimationType estimationType,
            int? estimatedDays,
            int? estimatedHours,
            int? estimatedMinutes,
            String? startDate,
            String? endDate,
            String startTime,
            String endTime,
            String color,
            String category,
            DateTime createdAt,
            DateTime updatedAt,
            bool isDirty,
            bool isDrafting,
            bool isDaily)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GoalModel() when $default != null:
        return $default(
            _that.id,
            _that.userId,
            _that.name,
            _that.description,
            _that.status,
            _that.estimationType,
            _that.estimatedDays,
            _that.estimatedHours,
            _that.estimatedMinutes,
            _that.startDate,
            _that.endDate,
            _that.startTime,
            _that.endTime,
            _that.color,
            _that.category,
            _that.createdAt,
            _that.updatedAt,
            _that.isDirty,
            _that.isDrafting,
            _that.isDaily);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _GoalModel implements GoalModel {
  const _GoalModel(
      {required this.id,
      this.userId,
      required this.name,
      this.description = '',
      required this.status,
      required this.estimationType,
      this.estimatedDays,
      this.estimatedHours,
      this.estimatedMinutes,
      this.startDate,
      this.endDate,
      this.startTime = '08:00',
      this.endTime = '23:00',
      this.color = '#6366f1',
      this.category = 'General',
      required this.createdAt,
      required this.updatedAt,
      this.isDirty = true,
      this.isDrafting = false,
      this.isDaily = false});

  @override
  final String id;
  @override
  final String? userId;
  @override
  final String name;
  @override
  @JsonKey()
  final String description;
  @override
  final GoalStatus status;
  @override
  final EstimationType estimationType;
  @override
  final int? estimatedDays;
  @override
  final int? estimatedHours;
  @override
  final int? estimatedMinutes;
  @override
  final String? startDate;
  @override
  final String? endDate;

  /// Clock time on [startDate], e.g. `08:00` (matches default day start).
  @override
  @JsonKey()
  final String startTime;

  /// Clock time on [endDate], e.g. `23:00` (matches default day end).
  @override
  @JsonKey()
  final String endTime;
  @override
  @JsonKey()
  final String color;
  @override
  @JsonKey()
  final String category;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  @JsonKey()
  final bool isDirty;

  /// True while the user is structuring the plan before Create schedule.
  @override
  @JsonKey()
  final bool isDrafting;

  /// Singleton container for standalone day-scoped tasks/sub-goals.
  @override
  @JsonKey()
  final bool isDaily;

  /// Create a copy of GoalModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$GoalModelCopyWith<_GoalModel> get copyWith =>
      __$GoalModelCopyWithImpl<_GoalModel>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _GoalModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.estimationType, estimationType) ||
                other.estimationType == estimationType) &&
            (identical(other.estimatedDays, estimatedDays) ||
                other.estimatedDays == estimatedDays) &&
            (identical(other.estimatedHours, estimatedHours) ||
                other.estimatedHours == estimatedHours) &&
            (identical(other.estimatedMinutes, estimatedMinutes) ||
                other.estimatedMinutes == estimatedMinutes) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.isDirty, isDirty) || other.isDirty == isDirty) &&
            (identical(other.isDrafting, isDrafting) ||
                other.isDrafting == isDrafting) &&
            (identical(other.isDaily, isDaily) || other.isDaily == isDaily));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        userId,
        name,
        description,
        status,
        estimationType,
        estimatedDays,
        estimatedHours,
        estimatedMinutes,
        startDate,
        endDate,
        startTime,
        endTime,
        color,
        category,
        createdAt,
        updatedAt,
        isDirty,
        isDrafting,
        isDaily
      ]);

  @override
  String toString() {
    return 'GoalModel(id: $id, userId: $userId, name: $name, description: $description, status: $status, estimationType: $estimationType, estimatedDays: $estimatedDays, estimatedHours: $estimatedHours, estimatedMinutes: $estimatedMinutes, startDate: $startDate, endDate: $endDate, startTime: $startTime, endTime: $endTime, color: $color, category: $category, createdAt: $createdAt, updatedAt: $updatedAt, isDirty: $isDirty, isDrafting: $isDrafting, isDaily: $isDaily)';
  }
}

/// @nodoc
abstract mixin class _$GoalModelCopyWith<$Res>
    implements $GoalModelCopyWith<$Res> {
  factory _$GoalModelCopyWith(
          _GoalModel value, $Res Function(_GoalModel) _then) =
      __$GoalModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String? userId,
      String name,
      String description,
      GoalStatus status,
      EstimationType estimationType,
      int? estimatedDays,
      int? estimatedHours,
      int? estimatedMinutes,
      String? startDate,
      String? endDate,
      String startTime,
      String endTime,
      String color,
      String category,
      DateTime createdAt,
      DateTime updatedAt,
      bool isDirty,
      bool isDrafting,
      bool isDaily});
}

/// @nodoc
class __$GoalModelCopyWithImpl<$Res> implements _$GoalModelCopyWith<$Res> {
  __$GoalModelCopyWithImpl(this._self, this._then);

  final _GoalModel _self;
  final $Res Function(_GoalModel) _then;

  /// Create a copy of GoalModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? userId = freezed,
    Object? name = null,
    Object? description = null,
    Object? status = null,
    Object? estimationType = null,
    Object? estimatedDays = freezed,
    Object? estimatedHours = freezed,
    Object? estimatedMinutes = freezed,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? startTime = null,
    Object? endTime = null,
    Object? color = null,
    Object? category = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? isDirty = null,
    Object? isDrafting = null,
    Object? isDaily = null,
  }) {
    return _then(_GoalModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: freezed == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String?,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as GoalStatus,
      estimationType: null == estimationType
          ? _self.estimationType
          : estimationType // ignore: cast_nullable_to_non_nullable
              as EstimationType,
      estimatedDays: freezed == estimatedDays
          ? _self.estimatedDays
          : estimatedDays // ignore: cast_nullable_to_non_nullable
              as int?,
      estimatedHours: freezed == estimatedHours
          ? _self.estimatedHours
          : estimatedHours // ignore: cast_nullable_to_non_nullable
              as int?,
      estimatedMinutes: freezed == estimatedMinutes
          ? _self.estimatedMinutes
          : estimatedMinutes // ignore: cast_nullable_to_non_nullable
              as int?,
      startDate: freezed == startDate
          ? _self.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as String?,
      endDate: freezed == endDate
          ? _self.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as String?,
      startTime: null == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      endTime: null == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String,
      color: null == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isDirty: null == isDirty
          ? _self.isDirty
          : isDirty // ignore: cast_nullable_to_non_nullable
              as bool,
      isDrafting: null == isDrafting
          ? _self.isDrafting
          : isDrafting // ignore: cast_nullable_to_non_nullable
              as bool,
      isDaily: null == isDaily
          ? _self.isDaily
          : isDaily // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
