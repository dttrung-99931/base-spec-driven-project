import 'package:dartz/dartz.dart';
import 'package:flutter_getx_base/core/error/app_error.dart';
import 'package:flutter_getx_base/shared/models/goal_item_model.dart';

abstract class GoalItemService {
  Future<Either<AppError, List<GoalItemModel>>> getAll();
  Future<Either<AppError, List<GoalItemModel>>> getByGoalId(String goalId);
  Future<Either<AppError, GoalItemModel?>> getById(String id);
  Future<Either<AppError, GoalItemModel>> create(GoalItemModel item);
  Future<Either<AppError, GoalItemModel>> update(GoalItemModel item);
  Future<Either<AppError, Unit>> delete(String id);
  Future<Either<AppError, Unit>> deleteByGoalId(String goalId);
}
