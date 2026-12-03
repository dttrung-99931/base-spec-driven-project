import 'package:dartz/dartz.dart';
import 'package:hive_ce/hive.dart';
import 'package:flutter_getx_base/core/constants/hive/hive_boxes.dart';
import 'package:flutter_getx_base/core/error/app_error.dart';
import 'package:flutter_getx_base/shared/dtos/goal_item_dto.dart';
import 'package:flutter_getx_base/shared/models/goal_item_model.dart';
import 'package:flutter_getx_base/shared/services/goal_item/goal_item_service.dart';

class GoalItemServiceImpl implements GoalItemService {
  Box get _box => Hive.box(HiveBoxes.goalItems);

  List<GoalItemModel> _allModels() {
    return _box.values
        .map(
          (raw) => GoalItemDto.fromMap(Map<dynamic, dynamic>.from(raw as Map))
              .toModel(),
        )
        .toList();
  }

  @override
  Future<Either<AppError, List<GoalItemModel>>> getAll() async {
    try {
      return Right(_allModels());
    } catch (e) {
      return Left(
        UnexpectedAppError(message: 'Failed to load goal items', exception: e),
      );
    }
  }

  @override
  Future<Either<AppError, List<GoalItemModel>>> getByGoalId(
    String goalId,
  ) async {
    try {
      return Right(
          _allModels().where((item) => item.goalId == goalId).toList());
    } catch (e) {
      return Left(
        UnexpectedAppError(message: 'Failed to load goal items', exception: e),
      );
    }
  }

  @override
  Future<Either<AppError, GoalItemModel?>> getById(String id) async {
    try {
      final raw = _box.get(id);
      if (raw == null) return const Right(null);
      return Right(
        GoalItemDto.fromMap(Map<dynamic, dynamic>.from(raw as Map)).toModel(),
      );
    } catch (e) {
      return Left(
        UnexpectedAppError(message: 'Failed to load goal item', exception: e),
      );
    }
  }

  @override
  Future<Either<AppError, GoalItemModel>> create(GoalItemModel item) async {
    try {
      final dto = GoalItemDto.fromModel(item.copyWith(isDirty: true));
      await _box.put(item.id, dto.toMap());
      return Right(dto.toModel());
    } catch (e) {
      return Left(
        UnexpectedAppError(message: 'Failed to create goal item', exception: e),
      );
    }
  }

  @override
  Future<Either<AppError, GoalItemModel>> update(GoalItemModel item) async {
    try {
      final updated = item.copyWith(
        updatedAt: DateTime.now(),
        isDirty: true,
      );
      final dto = GoalItemDto.fromModel(updated);
      await _box.put(item.id, dto.toMap());
      return Right(dto.toModel());
    } catch (e) {
      return Left(
        UnexpectedAppError(message: 'Failed to update goal item', exception: e),
      );
    }
  }

  @override
  Future<Either<AppError, Unit>> delete(String id) async {
    try {
      final idsToDelete = <String>{id};
      var added = true;
      while (added) {
        added = false;
        for (final item in _allModels()) {
          if (item.parentId != null &&
              idsToDelete.contains(item.parentId) &&
              !idsToDelete.contains(item.id)) {
            idsToDelete.add(item.id);
            added = true;
          }
        }
      }
      await _box.deleteAll(idsToDelete);
      return const Right(unit);
    } catch (e) {
      return Left(
        UnexpectedAppError(message: 'Failed to delete goal item', exception: e),
      );
    }
  }

  @override
  Future<Either<AppError, Unit>> deleteByGoalId(String goalId) async {
    try {
      final keys = _allModels()
          .where((item) => item.goalId == goalId)
          .map((item) => item.id)
          .toList();
      await _box.deleteAll(keys);
      return const Right(unit);
    } catch (e) {
      return Left(
        UnexpectedAppError(
          message: 'Failed to delete goal items',
          exception: e,
        ),
      );
    }
  }
}
