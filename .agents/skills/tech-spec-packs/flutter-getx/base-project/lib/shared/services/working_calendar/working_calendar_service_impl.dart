import 'package:dartz/dartz.dart';
import 'package:hive_ce/hive.dart';
import 'package:flutter_getx_base/core/constants/hive/hive_boxes.dart';
import 'package:flutter_getx_base/core/error/app_error.dart';
import 'package:flutter_getx_base/shared/dtos/working_calendar_config_dto.dart';
import 'package:flutter_getx_base/shared/models/working_calendar_config_model.dart';
import 'package:flutter_getx_base/shared/services/working_calendar/working_calendar_service.dart';

class WorkingCalendarServiceImpl implements WorkingCalendarService {
  Box get _box => Hive.box(HiveBoxes.workingCalendarConfig);

  @override
  Future<Either<AppError, WorkingCalendarConfigModel>> getConfig() async {
    try {
      final raw = _box.get(HiveBoxes.configKey);
      if (raw == null) {
        return Left(
          UnexpectedAppError(message: 'Working calendar config not found'),
        );
      }
      return Right(
        WorkingCalendarConfigDto.fromMap(
          Map<dynamic, dynamic>.from(raw as Map),
        ).toModel(),
      );
    } catch (e) {
      return Left(
        UnexpectedAppError(message: 'Failed to load config', exception: e),
      );
    }
  }

  @override
  Future<Either<AppError, WorkingCalendarConfigModel>> saveConfig(
    WorkingCalendarConfigModel config,
  ) async {
    try {
      final updated = config.copyWith(
        updatedAt: DateTime.now(),
        isDirty: true,
      );
      final dto = WorkingCalendarConfigDto.fromModel(updated);
      await _box.put(HiveBoxes.configKey, dto.toMap());
      return Right(dto.toModel());
    } catch (e) {
      return Left(
        UnexpectedAppError(message: 'Failed to save config', exception: e),
      );
    }
  }
}
