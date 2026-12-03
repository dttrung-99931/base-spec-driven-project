// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'goal_item_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GoalItemModel {
  String get id;
  String get goalId;
  String? get parentId;
  ItemType get type;
  String get name;
  String get description;

  /// Checklist under a task. Ignored for sub-goals.
  List<AcceptCriterion> get acceptCriteria;
  ItemStatus get status;
  String get date;
  String? get endDate;
  String get startTime;
  int get durationMinutes;
  int get elapsedSeconds;
  DateTime? get startedAt;
  String? get color;

  /// Shared id for recurring task copies; null = non-recurring.
  String? get seriesId;
  RecurrenceRule? get recurrenceRule;
  DateTime get createdAt;
  DateTime get updatedAt;
  bool get isDirty;

  /// Relative start on the plan-draft day/hour axis (minutes from origin).
  int get draftStartOffsetMinutes;

  /// Create a copy of GoalItemModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GoalItemModelCopyWith<GoalItemModel> get copyWith =>
      _$GoalItemModelCopyWithImpl<GoalItemModel>(
          this as GoalItemModel, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GoalItemModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.goalId, goalId) || other.goalId == goalId) &&
            (identical(other.parentId, parentId) ||
                other.parentId == parentId) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality()
                .equals(other.acceptCriteria, acceptCriteria) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.durationMinutes, durationMinutes) ||
                other.durationMinutes == durationMinutes) &&
            (identical(other.elapsedSeconds, elapsedSeconds) ||
                other.elapsedSeconds == elapsedSeconds) &&
            (identical(other.startedAt, startedAt) ||
                other.startedAt == startedAt) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.seriesId, seriesId) ||
                other.seriesId == seriesId) &&
            (identical(other.recurrenceRule, recurrenceRule) ||
                other.recurrenceRule == recurrenceRule) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.isDirty, isDirty) || other.isDirty == isDirty) &&
            (identical(
                    other.draftStartOffsetMinutes, draftStartOffsetMinutes) ||
                other.draftStartOffsetMinutes == draftStartOffsetMinutes));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        goalId,
        parentId,
        type,
        name,
        description,
        const DeepCollectionEquality().hash(acceptCriteria),
        status,
        date,
        endDate,
        startTime,
        durationMinutes,
        elapsedSeconds,
        startedAt,
        color,
        seriesId,
        recurrenceRule,
        createdAt,
        updatedAt,
        isDirty,
        draftStartOffsetMinutes
      ]);

  @override
  String toString() {
    return 'GoalItemModel(id: $id, goalId: $goalId, parentId: $parentId, type: $type, name: $name, description: $description, acceptCriteria: $acceptCriteria, status: $status, date: $date, endDate: $endDate, startTime: $startTime, durationMinutes: $durationMinutes, elapsedSeconds: $elapsedSeconds, startedAt: $startedAt, color: $color, seriesId: $seriesId, recurrenceRule: $recurrenceRule, createdAt: $createdAt, updatedAt: $updatedAt, isDirty: $isDirty, draftStartOffsetMinutes: $draftStartOffsetMinutes)';
  }
}

/// @nodoc
abstract mixin class $GoalItemModelCopyWith<$Res> {
  factory $GoalItemModelCopyWith(
          GoalItemModel value, $Res Function(GoalItemModel) _then) =
      _$GoalItemModelCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String goalId,
      String? parentId,
      ItemType type,
      String name,
      String description,
      List<AcceptCriterion> acceptCriteria,
      ItemStatus status,
      String date,
      String? endDate,
      String startTime,
      int durationMinutes,
      int elapsedSeconds,
      DateTime? startedAt,
      String? color,
      String? seriesId,
      RecurrenceRule? recurrenceRule,
      DateTime createdAt,
      DateTime updatedAt,
      bool isDirty,
      int draftStartOffsetMinutes});

  $RecurrenceRuleCopyWith<$Res>? get recurrenceRule;
}

/// @nodoc
class _$GoalItemModelCopyWithImpl<$Res>
    implements $GoalItemModelCopyWith<$Res> {
  _$GoalItemModelCopyWithImpl(this._self, this._then);

  final GoalItemModel _self;
  final $Res Function(GoalItemModel) _then;

  /// Create a copy of GoalItemModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? goalId = null,
    Object? parentId = freezed,
    Object? type = null,
    Object? name = null,
    Object? description = null,
    Object? acceptCriteria = null,
    Object? status = null,
    Object? date = null,
    Object? endDate = freezed,
    Object? startTime = null,
    Object? durationMinutes = null,
    Object? elapsedSeconds = null,
    Object? startedAt = freezed,
    Object? color = freezed,
    Object? seriesId = freezed,
    Object? recurrenceRule = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? isDirty = null,
    Object? draftStartOffsetMinutes = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      goalId: null == goalId
          ? _self.goalId
          : goalId // ignore: cast_nullable_to_non_nullable
              as String,
      parentId: freezed == parentId
          ? _self.parentId
          : parentId // ignore: cast_nullable_to_non_nullable
              as String?,
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as ItemType,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      acceptCriteria: null == acceptCriteria
          ? _self.acceptCriteria
          : acceptCriteria // ignore: cast_nullable_to_non_nullable
              as List<AcceptCriterion>,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as ItemStatus,
      date: null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      endDate: freezed == endDate
          ? _self.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as String?,
      startTime: null == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      durationMinutes: null == durationMinutes
          ? _self.durationMinutes
          : durationMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      elapsedSeconds: null == elapsedSeconds
          ? _self.elapsedSeconds
          : elapsedSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      startedAt: freezed == startedAt
          ? _self.startedAt
          : startedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      color: freezed == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String?,
      seriesId: freezed == seriesId
          ? _self.seriesId
          : seriesId // ignore: cast_nullable_to_non_nullable
              as String?,
      recurrenceRule: freezed == recurrenceRule
          ? _self.recurrenceRule
          : recurrenceRule // ignore: cast_nullable_to_non_nullable
              as RecurrenceRule?,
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
      draftStartOffsetMinutes: null == draftStartOffsetMinutes
          ? _self.draftStartOffsetMinutes
          : draftStartOffsetMinutes // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }

  /// Create a copy of GoalItemModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RecurrenceRuleCopyWith<$Res>? get recurrenceRule {
    if (_self.recurrenceRule == null) {
      return null;
    }

    return $RecurrenceRuleCopyWith<$Res>(_self.recurrenceRule!, (value) {
      return _then(_self.copyWith(recurrenceRule: value));
    });
  }
}

/// Adds pattern-matching-related methods to [GoalItemModel].
extension GoalItemModelPatterns on GoalItemModel {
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
    TResult Function(_GoalItemModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GoalItemModel() when $default != null:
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
    TResult Function(_GoalItemModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GoalItemModel():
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
    TResult? Function(_GoalItemModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GoalItemModel() when $default != null:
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
            String goalId,
            String? parentId,
            ItemType type,
            String name,
            String description,
            List<AcceptCriterion> acceptCriteria,
            ItemStatus status,
            String date,
            String? endDate,
            String startTime,
            int durationMinutes,
            int elapsedSeconds,
            DateTime? startedAt,
            String? color,
            String? seriesId,
            RecurrenceRule? recurrenceRule,
            DateTime createdAt,
            DateTime updatedAt,
            bool isDirty,
            int draftStartOffsetMinutes)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GoalItemModel() when $default != null:
        return $default(
            _that.id,
            _that.goalId,
            _that.parentId,
            _that.type,
            _that.name,
            _that.description,
            _that.acceptCriteria,
            _that.status,
            _that.date,
            _that.endDate,
            _that.startTime,
            _that.durationMinutes,
            _that.elapsedSeconds,
            _that.startedAt,
            _that.color,
            _that.seriesId,
            _that.recurrenceRule,
            _that.createdAt,
            _that.updatedAt,
            _that.isDirty,
            _that.draftStartOffsetMinutes);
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
            String goalId,
            String? parentId,
            ItemType type,
            String name,
            String description,
            List<AcceptCriterion> acceptCriteria,
            ItemStatus status,
            String date,
            String? endDate,
            String startTime,
            int durationMinutes,
            int elapsedSeconds,
            DateTime? startedAt,
            String? color,
            String? seriesId,
            RecurrenceRule? recurrenceRule,
            DateTime createdAt,
            DateTime updatedAt,
            bool isDirty,
            int draftStartOffsetMinutes)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GoalItemModel():
        return $default(
            _that.id,
            _that.goalId,
            _that.parentId,
            _that.type,
            _that.name,
            _that.description,
            _that.acceptCriteria,
            _that.status,
            _that.date,
            _that.endDate,
            _that.startTime,
            _that.durationMinutes,
            _that.elapsedSeconds,
            _that.startedAt,
            _that.color,
            _that.seriesId,
            _that.recurrenceRule,
            _that.createdAt,
            _that.updatedAt,
            _that.isDirty,
            _that.draftStartOffsetMinutes);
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
            String goalId,
            String? parentId,
            ItemType type,
            String name,
            String description,
            List<AcceptCriterion> acceptCriteria,
            ItemStatus status,
            String date,
            String? endDate,
            String startTime,
            int durationMinutes,
            int elapsedSeconds,
            DateTime? startedAt,
            String? color,
            String? seriesId,
            RecurrenceRule? recurrenceRule,
            DateTime createdAt,
            DateTime updatedAt,
            bool isDirty,
            int draftStartOffsetMinutes)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GoalItemModel() when $default != null:
        return $default(
            _that.id,
            _that.goalId,
            _that.parentId,
            _that.type,
            _that.name,
            _that.description,
            _that.acceptCriteria,
            _that.status,
            _that.date,
            _that.endDate,
            _that.startTime,
            _that.durationMinutes,
            _that.elapsedSeconds,
            _that.startedAt,
            _that.color,
            _that.seriesId,
            _that.recurrenceRule,
            _that.createdAt,
            _that.updatedAt,
            _that.isDirty,
            _that.draftStartOffsetMinutes);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _GoalItemModel implements GoalItemModel {
  const _GoalItemModel(
      {required this.id,
      required this.goalId,
      this.parentId,
      required this.type,
      required this.name,
      this.description = '',
      final List<AcceptCriterion> acceptCriteria = const [],
      required this.status,
      required this.date,
      this.endDate,
      required this.startTime,
      required this.durationMinutes,
      this.elapsedSeconds = 0,
      this.startedAt,
      this.color,
      this.seriesId,
      this.recurrenceRule,
      required this.createdAt,
      required this.updatedAt,
      this.isDirty = true,
      this.draftStartOffsetMinutes = 0})
      : _acceptCriteria = acceptCriteria;

  @override
  final String id;
  @override
  final String goalId;
  @override
  final String? parentId;
  @override
  final ItemType type;
  @override
  final String name;
  @override
  @JsonKey()
  final String description;

  /// Checklist under a task. Ignored for sub-goals.
  final List<AcceptCriterion> _acceptCriteria;

  /// Checklist under a task. Ignored for sub-goals.
  @override
  @JsonKey()
  List<AcceptCriterion> get acceptCriteria {
    if (_acceptCriteria is EqualUnmodifiableListView) return _acceptCriteria;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_acceptCriteria);
  }

  @override
  final ItemStatus status;
  @override
  final String date;
  @override
  final String? endDate;
  @override
  final String startTime;
  @override
  final int durationMinutes;
  @override
  @JsonKey()
  final int elapsedSeconds;
  @override
  final DateTime? startedAt;
  @override
  final String? color;

  /// Shared id for recurring task copies; null = non-recurring.
  @override
  final String? seriesId;
  @override
  final RecurrenceRule? recurrenceRule;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  @JsonKey()
  final bool isDirty;

  /// Relative start on the plan-draft day/hour axis (minutes from origin).
  @override
  @JsonKey()
  final int draftStartOffsetMinutes;

  /// Create a copy of GoalItemModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$GoalItemModelCopyWith<_GoalItemModel> get copyWith =>
      __$GoalItemModelCopyWithImpl<_GoalItemModel>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _GoalItemModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.goalId, goalId) || other.goalId == goalId) &&
            (identical(other.parentId, parentId) ||
                other.parentId == parentId) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality()
                .equals(other._acceptCriteria, _acceptCriteria) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.durationMinutes, durationMinutes) ||
                other.durationMinutes == durationMinutes) &&
            (identical(other.elapsedSeconds, elapsedSeconds) ||
                other.elapsedSeconds == elapsedSeconds) &&
            (identical(other.startedAt, startedAt) ||
                other.startedAt == startedAt) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.seriesId, seriesId) ||
                other.seriesId == seriesId) &&
            (identical(other.recurrenceRule, recurrenceRule) ||
                other.recurrenceRule == recurrenceRule) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.isDirty, isDirty) || other.isDirty == isDirty) &&
            (identical(
                    other.draftStartOffsetMinutes, draftStartOffsetMinutes) ||
                other.draftStartOffsetMinutes == draftStartOffsetMinutes));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        goalId,
        parentId,
        type,
        name,
        description,
        const DeepCollectionEquality().hash(_acceptCriteria),
        status,
        date,
        endDate,
        startTime,
        durationMinutes,
        elapsedSeconds,
        startedAt,
        color,
        seriesId,
        recurrenceRule,
        createdAt,
        updatedAt,
        isDirty,
        draftStartOffsetMinutes
      ]);

  @override
  String toString() {
    return 'GoalItemModel(id: $id, goalId: $goalId, parentId: $parentId, type: $type, name: $name, description: $description, acceptCriteria: $acceptCriteria, status: $status, date: $date, endDate: $endDate, startTime: $startTime, durationMinutes: $durationMinutes, elapsedSeconds: $elapsedSeconds, startedAt: $startedAt, color: $color, seriesId: $seriesId, recurrenceRule: $recurrenceRule, createdAt: $createdAt, updatedAt: $updatedAt, isDirty: $isDirty, draftStartOffsetMinutes: $draftStartOffsetMinutes)';
  }
}

/// @nodoc
abstract mixin class _$GoalItemModelCopyWith<$Res>
    implements $GoalItemModelCopyWith<$Res> {
  factory _$GoalItemModelCopyWith(
          _GoalItemModel value, $Res Function(_GoalItemModel) _then) =
      __$GoalItemModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String goalId,
      String? parentId,
      ItemType type,
      String name,
      String description,
      List<AcceptCriterion> acceptCriteria,
      ItemStatus status,
      String date,
      String? endDate,
      String startTime,
      int durationMinutes,
      int elapsedSeconds,
      DateTime? startedAt,
      String? color,
      String? seriesId,
      RecurrenceRule? recurrenceRule,
      DateTime createdAt,
      DateTime updatedAt,
      bool isDirty,
      int draftStartOffsetMinutes});

  @override
  $RecurrenceRuleCopyWith<$Res>? get recurrenceRule;
}

/// @nodoc
class __$GoalItemModelCopyWithImpl<$Res>
    implements _$GoalItemModelCopyWith<$Res> {
  __$GoalItemModelCopyWithImpl(this._self, this._then);

  final _GoalItemModel _self;
  final $Res Function(_GoalItemModel) _then;

  /// Create a copy of GoalItemModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? goalId = null,
    Object? parentId = freezed,
    Object? type = null,
    Object? name = null,
    Object? description = null,
    Object? acceptCriteria = null,
    Object? status = null,
    Object? date = null,
    Object? endDate = freezed,
    Object? startTime = null,
    Object? durationMinutes = null,
    Object? elapsedSeconds = null,
    Object? startedAt = freezed,
    Object? color = freezed,
    Object? seriesId = freezed,
    Object? recurrenceRule = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? isDirty = null,
    Object? draftStartOffsetMinutes = null,
  }) {
    return _then(_GoalItemModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      goalId: null == goalId
          ? _self.goalId
          : goalId // ignore: cast_nullable_to_non_nullable
              as String,
      parentId: freezed == parentId
          ? _self.parentId
          : parentId // ignore: cast_nullable_to_non_nullable
              as String?,
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as ItemType,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      acceptCriteria: null == acceptCriteria
          ? _self._acceptCriteria
          : acceptCriteria // ignore: cast_nullable_to_non_nullable
              as List<AcceptCriterion>,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as ItemStatus,
      date: null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      endDate: freezed == endDate
          ? _self.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as String?,
      startTime: null == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      durationMinutes: null == durationMinutes
          ? _self.durationMinutes
          : durationMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      elapsedSeconds: null == elapsedSeconds
          ? _self.elapsedSeconds
          : elapsedSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      startedAt: freezed == startedAt
          ? _self.startedAt
          : startedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      color: freezed == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String?,
      seriesId: freezed == seriesId
          ? _self.seriesId
          : seriesId // ignore: cast_nullable_to_non_nullable
              as String?,
      recurrenceRule: freezed == recurrenceRule
          ? _self.recurrenceRule
          : recurrenceRule // ignore: cast_nullable_to_non_nullable
              as RecurrenceRule?,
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
      draftStartOffsetMinutes: null == draftStartOffsetMinutes
          ? _self.draftStartOffsetMinutes
          : draftStartOffsetMinutes // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }

  /// Create a copy of GoalItemModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RecurrenceRuleCopyWith<$Res>? get recurrenceRule {
    if (_self.recurrenceRule == null) {
      return null;
    }

    return $RecurrenceRuleCopyWith<$Res>(_self.recurrenceRule!, (value) {
      return _then(_self.copyWith(recurrenceRule: value));
    });
  }
}

// dart format on
