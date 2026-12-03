import 'package:dartz/dartz.dart';
import 'package:hive_ce/hive.dart';
import 'package:flutter_getx_base/core/constants/hive/hive_boxes.dart';
import 'package:flutter_getx_base/core/error/app_error.dart';
import 'package:flutter_getx_base/shared/dtos/break_dto.dart';
import 'package:flutter_getx_base/shared/dtos/break_exception_dto.dart';
import 'package:flutter_getx_base/shared/models/break/break_exception.dart';
import 'package:flutter_getx_base/shared/models/break/break_model.dart';
import 'package:flutter_getx_base/shared/models/break/resolved_break.dart';
import 'package:flutter_getx_base/shared/services/break/break_service.dart';
import 'package:uuid/uuid.dart';

class BreakServiceImpl implements BreakService {
  Box get _breaksBox => Hive.box(HiveBoxes.breaks);
  Box get _exceptionsBox => Hive.box(HiveBoxes.breakExceptions);

  @override
  Future<Either<AppError, List<BreakModel>>> listBreaks() async {
    try {
      final items = _breaksBox.values
          .map(
            (raw) => BreakDto.fromMap(
              Map<dynamic, dynamic>.from(raw as Map),
            ).toModel(),
          )
          .toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));
      return Right(items);
    } catch (e) {
      return Left(
        UnexpectedAppError(message: 'Failed to load breaks', exception: e),
      );
    }
  }

  @override
  Future<Either<AppError, List<BreakException>>> listExceptions() async {
    try {
      final items = _exceptionsBox.values
          .map(
            (raw) => BreakExceptionDto.fromMap(
              Map<dynamic, dynamic>.from(raw as Map),
            ).toModel(),
          )
          .toList();
      return Right(items);
    } catch (e) {
      return Left(
        UnexpectedAppError(
          message: 'Failed to load break exceptions',
          exception: e,
        ),
      );
    }
  }

  @override
  Future<Either<AppError, BreakModel>> saveBreak(BreakModel breakItem) async {
    try {
      final updated = breakItem.copyWith(updatedAt: DateTime.now());
      await _breaksBox.put(updated.id, BreakDto.fromModel(updated).toMap());
      return Right(updated);
    } catch (e) {
      return Left(
        UnexpectedAppError(message: 'Failed to save break', exception: e),
      );
    }
  }

  @override
  Future<Either<AppError, Unit>> deleteBreak(String breakId) async {
    try {
      await _breaksBox.delete(breakId);
      final exceptionKeys = _exceptionsBox.keys.where((key) {
        final raw = _exceptionsBox.get(key);
        if (raw is! Map) return false;
        return raw['breakId'] == breakId;
      }).toList();
      await _exceptionsBox.deleteAll(exceptionKeys);
      return const Right(unit);
    } catch (e) {
      return Left(
        UnexpectedAppError(message: 'Failed to delete break', exception: e),
      );
    }
  }

  @override
  Future<Either<AppError, BreakException>> upsertException(
    BreakException exception,
  ) async {
    try {
      final existing = _findException(exception.breakId, exception.date);
      final toSave = exception.copyWith(
        id: existing?.id ?? exception.id,
        updatedAt: DateTime.now(),
      );
      await _exceptionsBox.put(
        toSave.id,
        BreakExceptionDto.fromModel(toSave).toMap(),
      );
      return Right(toSave);
    } catch (e) {
      return Left(
        UnexpectedAppError(
          message: 'Failed to save break exception',
          exception: e,
        ),
      );
    }
  }

  @override
  Future<Either<AppError, Unit>> deleteException(String exceptionId) async {
    try {
      await _exceptionsBox.delete(exceptionId);
      return const Right(unit);
    } catch (e) {
      return Left(
        UnexpectedAppError(
          message: 'Failed to delete break exception',
          exception: e,
        ),
      );
    }
  }

  @override
  Future<Either<AppError, List<ResolvedBreak>>> breaksForDate(
    String dateKey,
  ) async {
    try {
      final templates = _breaksBox.values
          .map(
            (raw) => BreakDto.fromMap(
              Map<dynamic, dynamic>.from(raw as Map),
            ).toModel(),
          )
          .toList();
      final resolved = <ResolvedBreak>[];
      for (final template in templates) {
        final exception = _findException(template.id, dateKey);
        if (exception != null && exception.deleted) continue;
        if (exception == null) {
          resolved.add(ResolvedBreak.fromTemplate(template, dateKey));
          continue;
        }
        resolved.add(
          ResolvedBreak(
            breakId: template.id,
            date: dateKey,
            name: exception.name ?? template.name,
            description: exception.description ?? template.description,
            startTime: exception.startTime ?? template.startTime,
            durationMinutes:
                exception.durationMinutes ?? template.durationMinutes,
            color: exception.color ?? template.color,
            hasException: true,
          ),
        );
      }
      resolved.sort((a, b) => a.startTime.compareTo(b.startTime));
      return Right(resolved);
    } catch (e) {
      return Left(
        UnexpectedAppError(
          message: 'Failed to resolve breaks for date',
          exception: e,
        ),
      );
    }
  }

  BreakException? _findException(String breakId, String dateKey) {
    for (final raw in _exceptionsBox.values) {
      if (raw is! Map) continue;
      final model = BreakExceptionDto.fromMap(
        Map<dynamic, dynamic>.from(raw),
      ).toModel();
      if (model.breakId == breakId && model.date == dateKey) return model;
    }
    return null;
  }

  /// Helper for callers that need a fresh exception id.
  static String newExceptionId() => const Uuid().v4();
}
