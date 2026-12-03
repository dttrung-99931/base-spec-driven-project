// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recurrence_rule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RecurrenceRule {
  int get every;
  RecurrenceUnit get unit;
  RecurrenceDayScope get dayScope;

  /// Weekday numbers matching [DateTime.weekday] (1 = Mon … 7 = Sun).
  List<int> get selectedWeekdays;

  /// Create a copy of RecurrenceRule
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RecurrenceRuleCopyWith<RecurrenceRule> get copyWith =>
      _$RecurrenceRuleCopyWithImpl<RecurrenceRule>(
          this as RecurrenceRule, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RecurrenceRule &&
            (identical(other.every, every) || other.every == every) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.dayScope, dayScope) ||
                other.dayScope == dayScope) &&
            const DeepCollectionEquality()
                .equals(other.selectedWeekdays, selectedWeekdays));
  }

  @override
  int get hashCode => Object.hash(runtimeType, every, unit, dayScope,
      const DeepCollectionEquality().hash(selectedWeekdays));

  @override
  String toString() {
    return 'RecurrenceRule(every: $every, unit: $unit, dayScope: $dayScope, selectedWeekdays: $selectedWeekdays)';
  }
}

/// @nodoc
abstract mixin class $RecurrenceRuleCopyWith<$Res> {
  factory $RecurrenceRuleCopyWith(
          RecurrenceRule value, $Res Function(RecurrenceRule) _then) =
      _$RecurrenceRuleCopyWithImpl;
  @useResult
  $Res call(
      {int every,
      RecurrenceUnit unit,
      RecurrenceDayScope dayScope,
      List<int> selectedWeekdays});
}

/// @nodoc
class _$RecurrenceRuleCopyWithImpl<$Res>
    implements $RecurrenceRuleCopyWith<$Res> {
  _$RecurrenceRuleCopyWithImpl(this._self, this._then);

  final RecurrenceRule _self;
  final $Res Function(RecurrenceRule) _then;

  /// Create a copy of RecurrenceRule
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? every = null,
    Object? unit = null,
    Object? dayScope = null,
    Object? selectedWeekdays = null,
  }) {
    return _then(_self.copyWith(
      every: null == every
          ? _self.every
          : every // ignore: cast_nullable_to_non_nullable
              as int,
      unit: null == unit
          ? _self.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as RecurrenceUnit,
      dayScope: null == dayScope
          ? _self.dayScope
          : dayScope // ignore: cast_nullable_to_non_nullable
              as RecurrenceDayScope,
      selectedWeekdays: null == selectedWeekdays
          ? _self.selectedWeekdays
          : selectedWeekdays // ignore: cast_nullable_to_non_nullable
              as List<int>,
    ));
  }
}

/// Adds pattern-matching-related methods to [RecurrenceRule].
extension RecurrenceRulePatterns on RecurrenceRule {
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
    TResult Function(_RecurrenceRule value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RecurrenceRule() when $default != null:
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
    TResult Function(_RecurrenceRule value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecurrenceRule():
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
    TResult? Function(_RecurrenceRule value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecurrenceRule() when $default != null:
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
    TResult Function(int every, RecurrenceUnit unit,
            RecurrenceDayScope dayScope, List<int> selectedWeekdays)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RecurrenceRule() when $default != null:
        return $default(
            _that.every, _that.unit, _that.dayScope, _that.selectedWeekdays);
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
    TResult Function(int every, RecurrenceUnit unit,
            RecurrenceDayScope dayScope, List<int> selectedWeekdays)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecurrenceRule():
        return $default(
            _that.every, _that.unit, _that.dayScope, _that.selectedWeekdays);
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
    TResult? Function(int every, RecurrenceUnit unit,
            RecurrenceDayScope dayScope, List<int> selectedWeekdays)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecurrenceRule() when $default != null:
        return $default(
            _that.every, _that.unit, _that.dayScope, _that.selectedWeekdays);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _RecurrenceRule implements RecurrenceRule {
  const _RecurrenceRule(
      {this.every = 1,
      this.unit = RecurrenceUnit.day,
      this.dayScope = RecurrenceDayScope.everyDay,
      final List<int> selectedWeekdays = const []})
      : _selectedWeekdays = selectedWeekdays;

  @override
  @JsonKey()
  final int every;
  @override
  @JsonKey()
  final RecurrenceUnit unit;
  @override
  @JsonKey()
  final RecurrenceDayScope dayScope;

  /// Weekday numbers matching [DateTime.weekday] (1 = Mon … 7 = Sun).
  final List<int> _selectedWeekdays;

  /// Weekday numbers matching [DateTime.weekday] (1 = Mon … 7 = Sun).
  @override
  @JsonKey()
  List<int> get selectedWeekdays {
    if (_selectedWeekdays is EqualUnmodifiableListView)
      return _selectedWeekdays;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_selectedWeekdays);
  }

  /// Create a copy of RecurrenceRule
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RecurrenceRuleCopyWith<_RecurrenceRule> get copyWith =>
      __$RecurrenceRuleCopyWithImpl<_RecurrenceRule>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RecurrenceRule &&
            (identical(other.every, every) || other.every == every) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.dayScope, dayScope) ||
                other.dayScope == dayScope) &&
            const DeepCollectionEquality()
                .equals(other._selectedWeekdays, _selectedWeekdays));
  }

  @override
  int get hashCode => Object.hash(runtimeType, every, unit, dayScope,
      const DeepCollectionEquality().hash(_selectedWeekdays));

  @override
  String toString() {
    return 'RecurrenceRule(every: $every, unit: $unit, dayScope: $dayScope, selectedWeekdays: $selectedWeekdays)';
  }
}

/// @nodoc
abstract mixin class _$RecurrenceRuleCopyWith<$Res>
    implements $RecurrenceRuleCopyWith<$Res> {
  factory _$RecurrenceRuleCopyWith(
          _RecurrenceRule value, $Res Function(_RecurrenceRule) _then) =
      __$RecurrenceRuleCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int every,
      RecurrenceUnit unit,
      RecurrenceDayScope dayScope,
      List<int> selectedWeekdays});
}

/// @nodoc
class __$RecurrenceRuleCopyWithImpl<$Res>
    implements _$RecurrenceRuleCopyWith<$Res> {
  __$RecurrenceRuleCopyWithImpl(this._self, this._then);

  final _RecurrenceRule _self;
  final $Res Function(_RecurrenceRule) _then;

  /// Create a copy of RecurrenceRule
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? every = null,
    Object? unit = null,
    Object? dayScope = null,
    Object? selectedWeekdays = null,
  }) {
    return _then(_RecurrenceRule(
      every: null == every
          ? _self.every
          : every // ignore: cast_nullable_to_non_nullable
              as int,
      unit: null == unit
          ? _self.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as RecurrenceUnit,
      dayScope: null == dayScope
          ? _self.dayScope
          : dayScope // ignore: cast_nullable_to_non_nullable
              as RecurrenceDayScope,
      selectedWeekdays: null == selectedWeekdays
          ? _self._selectedWeekdays
          : selectedWeekdays // ignore: cast_nullable_to_non_nullable
              as List<int>,
    ));
  }
}

// dart format on
