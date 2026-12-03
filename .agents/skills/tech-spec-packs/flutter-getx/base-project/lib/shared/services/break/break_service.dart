import 'package:dartz/dartz.dart';
import 'package:flutter_getx_base/core/error/app_error.dart';
import 'package:flutter_getx_base/shared/models/break/break_exception.dart';
import 'package:flutter_getx_base/shared/models/break/break_model.dart';
import 'package:flutter_getx_base/shared/models/break/resolved_break.dart';

abstract class BreakService {
  Future<Either<AppError, List<BreakModel>>> listBreaks();

  Future<Either<AppError, List<BreakException>>> listExceptions();

  Future<Either<AppError, BreakModel>> saveBreak(BreakModel breakItem);

  Future<Either<AppError, Unit>> deleteBreak(String breakId);

  Future<Either<AppError, BreakException>> upsertException(
    BreakException exception,
  );

  Future<Either<AppError, Unit>> deleteException(String exceptionId);

  /// Templates resolved for [dateKey] (YYYY-MM-DD), omitting deleted days.
  Future<Either<AppError, List<ResolvedBreak>>> breaksForDate(String dateKey);
}
