import 'package:dartz/dartz.dart';
import 'package:flutter_getx_base/core/error/app_error.dart';
import 'package:flutter_getx_base/shared/models/working_calendar_config_model.dart';

abstract class WorkingCalendarService {
  Future<Either<AppError, WorkingCalendarConfigModel>> getConfig();
  Future<Either<AppError, WorkingCalendarConfigModel>> saveConfig(
    WorkingCalendarConfigModel config,
  );
}
