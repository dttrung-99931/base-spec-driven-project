import 'package:dartz/dartz.dart';
import 'package:hive_ce/hive.dart';
import 'package:flutter_getx_base/core/constants/hive/hive_boxes.dart';
import 'package:flutter_getx_base/core/error/app_error.dart';
import 'package:flutter_getx_base/shared/dtos/goal_dto.dart';
import 'package:flutter_getx_base/shared/models/goal_model.dart';
import 'package:flutter_getx_base/shared/services/goal/goal_service.dart';

class GoalServiceImpl implements GoalService {
  Box get _box => Hive.box(HiveBoxes.goals);

  @override
  Future<Either<AppError, List<GoalModel>>> getAll() async {
    try {
      final goals = _box.values
          .map((raw) => GoalDto.fromMap(Map<dynamic, dynamic>.from(raw as Map)))
          .map((dto) => dto.toModel())
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return Right(goals);
    } catch (e) {
      return Left(
          UnexpectedAppError(message: 'Failed to load goals', exception: e));
    }
  }

  @override
  Future<Either<AppError, GoalModel?>> getById(String id) async {
    try {
      final raw = _box.get(id);
      if (raw == null) return const Right(null);
      return Right(
        GoalDto.fromMap(Map<dynamic, dynamic>.from(raw as Map)).toModel(),
      );
    } catch (e) {
      return Left(
          UnexpectedAppError(message: 'Failed to load goal', exception: e));
    }
  }

  @override
  Future<Either<AppError, GoalModel>> create(GoalModel goal) async {
    try {
      final dto = GoalDto.fromModel(goal.copyWith(isDirty: true));
      await _box.put(goal.id, dto.toMap());
      return Right(dto.toModel());
    } catch (e) {
      return Left(
          UnexpectedAppError(message: 'Failed to create goal', exception: e));
    }
  }

  @override
  Future<Either<AppError, GoalModel>> update(GoalModel goal) async {
    try {
      final updated = goal.copyWith(
        updatedAt: DateTime.now(),
        isDirty: true,
      );
      final dto = GoalDto.fromModel(updated);
      await _box.put(goal.id, dto.toMap());
      return Right(dto.toModel());
    } catch (e) {
      return Left(
          UnexpectedAppError(message: 'Failed to update goal', exception: e));
    }
  }

  @override
  Future<Either<AppError, Unit>> delete(String id) async {
    try {
      await _box.delete(id);
      return const Right(unit);
    } catch (e) {
      return Left(
          UnexpectedAppError(message: 'Failed to delete goal', exception: e));
    }
  }
}
