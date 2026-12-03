import 'package:get/get.dart';
import 'package:flutter_getx_base/core/base/base_controller.dart';
import 'package:flutter_getx_base/shared/models/working_calendar_config_model.dart';
import 'package:flutter_getx_base/shared/services/working_calendar/working_calendar_service.dart';

/// Minimal shell controller: load/save working-calendar config for Settings.
class HomeController extends BaseController {
  HomeController({required WorkingCalendarService workingCalendarService})
      : _workingCalendarService = workingCalendarService;

  final WorkingCalendarService _workingCalendarService;

  final Rxn<WorkingCalendarConfigModel> configRx = Rxn();

  WorkingCalendarConfigModel? get config => configRx.value;

  @override
  Future<void> onInit() async {
    await loadConfig();
    super.onInit();
  }

  Future<void> loadConfig() async {
    final result = await _workingCalendarService.getConfig();
    result.fold(
      onErrorDefault,
      (config) => configRx.value = config,
    );
  }

  Future<void> saveConfig(WorkingCalendarConfigModel config) async {
    await handleServiceResult(
      serviceResult: _workingCalendarService.saveConfig(config),
      onSuccess: (saved) => configRx.value = saved,
    );
  }
}
