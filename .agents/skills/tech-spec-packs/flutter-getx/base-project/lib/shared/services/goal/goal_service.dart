import 'package:dartz/dartz.dart';
import 'package:flutter_getx_base/core/error/app_error.dart';
import 'package:flutter_getx_base/shared/models/goal_model.dart';

abstract class GoalService {
  Future<Either<AppError, List<GoalModel>>> getAll();
  Future<Either<AppError, GoalModel?>> getById(String id);
  Future<Either<AppError, GoalModel>> create(GoalModel goal);
  Future<Either<AppError, GoalModel>> update(GoalModel goal);
  Future<Either<AppError, Unit>> delete(String id);
}
