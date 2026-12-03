import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter_getx_base/core/constants/colors.dart';
import 'package:flutter_getx_base/core/translation/app_translation.dart';
import 'package:flutter_getx_base/core/utils/time_of_day_utils.dart';
import 'package:flutter_getx_base/features/settings/controller.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/models/working_calendar_config_model.dart';
import 'package:flutter_getx_base/shared/widgets/button/app_button.dart';
import 'package:flutter_getx_base/shared/widgets/sound_mode_tile.dart';

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({super.key, required this.config});

  final WorkingCalendarConfigModel config;

  static Future<WorkingCalendarConfigModel?> show(
    BuildContext context,
    WorkingCalendarConfigModel config,
  ) {
    return showDialog<WorkingCalendarConfigModel>(
      context: context,
      builder: (_) => SettingsDialog(config: config),
    );
  }

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  static const _hintStyle = TextStyle(
    color: AppColors.slate400,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );
  static const _inputStyle = TextStyle(
    color: AppColors.slate900,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  late List<int> workingDays;
  late double breakMinutes;
  late SoundMode soundMode;
  late bool notificationsEnabled;
  late final String _languageCodeAtOpen;
  late final TextEditingController startController;
  late final TextEditingController endController;
  late final TextEditingController taskMinutesController;
  late final TextEditingController subGoalDaysController;

  @override
  void initState() {
    super.initState();
    workingDays = [...widget.config.workingDays];
    breakMinutes = widget.config.breakBetweenTasksMinutes.toDouble();
    soundMode = widget.config.soundMode;
    notificationsEnabled = widget.config.notificationsEnabled;
    _languageCodeAtOpen =
        Get.find<SettingController>().currentLocale.languageCode;
    startController = TextEditingController(text: widget.config.dayStartTime);
    endController = TextEditingController(text: widget.config.dayEndTime);
    startController.addListener(_onWorkingHoursChanged);
    endController.addListener(_onWorkingHoursChanged);
    taskMinutesController = TextEditingController(
      text: '${widget.config.defaultTaskEstimatedMinutes}',
    );
    subGoalDaysController = TextEditingController(
      text: '${widget.config.defaultSubGoalEstimatedDays}',
    );
  }

  @override
  void dispose() {
    startController.removeListener(_onWorkingHoursChanged);
    endController.removeListener(_onWorkingHoursChanged);
    startController.dispose();
    endController.dispose();
    taskMinutesController.dispose();
    subGoalDaysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const days = <int, String>{
      1: 'mon',
      2: 'tue',
      3: 'wed',
      4: 'thu',
      5: 'fri',
      6: 'sat',
      0: 'sun',
    };

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) return;
        // Cancel / barrier dismiss — restore language previewed in the dialog.
        if (result == null) _restoreLanguageIfNeeded();
      },
      child: Dialog(
      insetPadding: const EdgeInsets.all(16),
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 540,
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.slate100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      LucideIcons.slidersHorizontal,
                      size: 16,
                      color: AppColors.slate700,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'working_calendar_setup'.tr,
                          style: const TextStyle(
                            color: AppColors.slate900,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'working_calendar_description'.tr,
                          style: const TextStyle(
                            color: AppColors.slate500,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      LucideIcons.x,
                      size: 18,
                      color: AppColors.slate400,
                    ),
                  ),
                ],
              ),
              const Divider(height: 28, color: AppColors.slate100),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Label(text: 'language'.tr),
                      const _LanguageSwitch(),
                      const SizedBox(height: 16),
                      _Label(text: 'working_days'.tr),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: days.entries.map((entry) {
                          final selected = workingDays.contains(entry.key);
                          return Material(
                            color:
                                selected ? AppColors.black80 : AppColors.white,
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              onTap: () => _toggleDay(entry.key),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.black80
                                        : AppColors.slate300,
                                  ),
                                ),
                                child: Text(
                                  entry.value.tr,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? AppColors.white
                                        : AppColors.slate600,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      _WorkingHoursInADay(
                        startField: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Label(text: 'day_start_time'.tr),
                            _timeField(
                              controller: startController,
                              helpText: 'day_start_time'.tr,
                            ),
                          ],
                        ),
                        endField: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Label(text: 'day_end_time'.tr),
                            _timeField(
                              controller: endController,
                              helpText: 'day_end_time'.tr,
                            ),
                          ],
                        ),
                        breakHoursLabel: () => _hoursLabel(_breakMinutesInRange()),
                        workingHoursLabel: () =>
                            _hoursLabel(_workingMinutesInRange()),
                      ),
                      const SizedBox(height: 14),
                      _Label(text: 'break_between_tasks'.tr),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          border: Border.all(color: AppColors.slate300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  LucideIcons.coffee,
                                  size: 15,
                                  color: AppColors.slate500,
                                ),
                                const Spacer(),
                                Text(
                                  '${breakMinutes.round()} ${'minutes'.tr}',
                                  style: const TextStyle(
                                    color: AppColors.slate900,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 4,
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 7,
                                ),
                                overlayShape: const RoundSliderOverlayShape(
                                  overlayRadius: 14,
                                ),
                                activeTrackColor: AppColors.black80,
                                inactiveTrackColor: AppColors.slate200,
                                thumbColor: AppColors.black80,
                              ),
                              child: Slider(
                                value: breakMinutes,
                                min: 0,
                                max: 45,
                                divisions: 9,
                                onChanged: (value) {
                                  setState(() => breakMinutes = value);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _Label(text: 'default_task_estimate'.tr),
                                _FieldBox(
                                  child: TextField(
                                    controller: taskMinutesController,
                                    style: _inputStyle,
                                    keyboardType: TextInputType.number,
                                    decoration: _plainDecoration(hint: '45'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _Label(text: 'default_sub_goal_estimate'.tr),
                                _FieldBox(
                                  child: TextField(
                                    controller: subGoalDaysController,
                                    style: _inputStyle,
                                    keyboardType: TextInputType.number,
                                    decoration: _plainDecoration(hint: '2'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SoundModeTile(
                        value: soundMode,
                        onChanged: (value) =>
                            setState(() => soundMode = value),
                      ),
                      const SizedBox(height: 6),
                      _SwitchTile(
                        icon: LucideIcons.bell,
                        title: 'push_notifications'.tr,
                        subtitle: kIsWeb
                            ? 'push_notifications_unavailable_web'.tr
                            : null,
                        value: kIsWeb ? false : notificationsEnabled,
                        onChanged: kIsWeb
                            ? null
                            : (value) {
                                setState(() => notificationsEnabled = value);
                              },
                      ),
                      // Overlap is always on; setting hidden from Settings.
                      // const SizedBox(height: 6),
                      // _SwitchTile(
                      //   icon: LucideIcons.layers,
                      //   title: 'allow_time_overlap'.tr,
                      //   value: allowTimeOverlap,
                      //   onChanged: (value) {
                      //     setState(() => allowTimeOverlap = value);
                      //   },
                      // ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.only(top: 12),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  border: Border(
                    top: BorderSide(color: AppColors.slate100),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'cancel'.tr,
                        style: const TextStyle(
                          color: AppColors.slate600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppButton(
                      size: ShadButtonSize.sm,
                      onPressed: _save,
                      child: Text(
                        'save_configuration'.tr,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  InputDecoration _plainDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: _hintStyle,
      isDense: true,
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      contentPadding: EdgeInsets.zero,
    );
  }

  void _onWorkingHoursChanged() {
    if (mounted) setState(() {});
  }

  Widget _timeField({
    required TextEditingController controller,
    required String helpText,
  }) {
    return InkWell(
      onTap: () => _pickWorkingTime(controller, helpText),
      borderRadius: BorderRadius.circular(12),
      child: _FieldBox(
        child: Row(
          children: [
            const Icon(LucideIcons.clock3, size: 16, color: AppColors.slate500),
            const SizedBox(width: 8),
            Text(controller.text, style: _inputStyle),
          ],
        ),
      ),
    );
  }

  Future<void> _pickWorkingTime(
    TextEditingController controller,
    String helpText,
  ) async {
    final minutes = TimeOfDayUtils.timeToMinutes(controller.text);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      helpText: helpText,
    );
    if (picked == null) return;
    controller.text = TimeOfDayUtils.minutesToTime(
      picked.hour * 60 + picked.minute,
    );
  }

  int _windowMinutes(TextEditingController controller) {
    final text = controller.text.trim();
    if (!RegExp(r'^\d{1,2}:\d{2}$').hasMatch(text)) return -1;
    return TimeOfDayUtils.timeToMinutes(text);
  }

  /// Break minutes overlapping the edited day range.
  /// Base pack has no breaks feature — always 0 (label still demonstrates totals).
  int _breakMinutesInRange() => 0;

  int _workingMinutesInRange() {
    final start = _windowMinutes(startController);
    final end = _windowMinutes(endController);
    if (start < 0 || end <= start) return 0;
    final net = end - start - _breakMinutesInRange();
    return net < 0 ? 0 : net;
  }

  String _hoursLabel(int minutes) {
    final hours = minutes / 60;
    if (hours == hours.roundToDouble()) return '${hours.round()}';
    return hours.toStringAsFixed(1);
  }

  void _toggleDay(int day) {
    setState(() {
      if (workingDays.contains(day)) {
        if (workingDays.length > 1) workingDays.remove(day);
      } else {
        workingDays.add(day);
      }
    });
  }

  void _restoreLanguageIfNeeded() {
    final settings = Get.find<SettingController>();
    if (settings.currentLocale.languageCode == _languageCodeAtOpen) return;
    settings.changeLanguage(_languageCodeAtOpen);
  }

  void _save() {
    Navigator.pop(
      context,
      widget.config.copyWith(
        workingDays: workingDays,
        dayStartTime: startController.text,
        dayEndTime: endController.text,
        breakBetweenTasksMinutes: breakMinutes.round(),
        defaultTaskEstimatedMinutes:
            int.tryParse(taskMinutesController.text) ?? 45,
        defaultSubGoalEstimatedDays:
            int.tryParse(subGoalDaysController.text) ?? 2,
        soundMode: soundMode,
        // Web cannot schedule OS notifications — never persist the toggle on.
        notificationsEnabled: kIsWeb ? false : notificationsEnabled,
        // Overlap toggle removed from Settings — always persist enabled.
        allowTimeOverlap: true,
        updatedAt: DateTime.now(),
      ),
    );
  }
}

class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch();

  static const _options = <(String, String)>[
    (AppTranslation.langeCodeEn, 'English'),
    (AppTranslation.langCodeVi, 'Tiếng Việt'),
  ];

  @override
  Widget build(BuildContext context) {
    final selected = Get.find<SettingController>().currentLocale.languageCode;
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final (code, label) in _options)
          _LanguageChip(
            label: label,
            selected: selected == code,
            onTap: () => Get.find<SettingController>().changeLanguage(code),
          ),
      ],
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.black80 : AppColors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? AppColors.black80 : AppColors.slate300,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.white : AppColors.slate600,
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkingHoursInADay extends StatelessWidget {
  const _WorkingHoursInADay({
    required this.startField,
    required this.endField,
    required this.breakHoursLabel,
    required this.workingHoursLabel,
  });

  final Widget startField;
  final Widget endField;
  final String Function() breakHoursLabel;
  final String Function() workingHoursLabel;

  @override
  Widget build(BuildContext context) {
    final breakHours = breakHoursLabel();
    final workingHours = workingHoursLabel();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        border: Border.all(color: AppColors.slate200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'working_hours_in_a_day'.tr,
            style: const TextStyle(
              color: AppColors.slate900,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: startField),
              const SizedBox(width: 10),
              Expanded(child: endField),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'total_working_hours'.trParams({'hours': workingHours}),
            style: const TextStyle(
              color: AppColors.slate700,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'total_break_hours'.trParams({'hours': breakHours}),
            style: const TextStyle(
              color: AppColors.slate700,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.slate700,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FieldBox extends StatelessWidget {
  const _FieldBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.slate300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.slate300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 14,
            color: enabled ? AppColors.slate500 : AppColors.slate400,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: enabled ? AppColors.slate800 : AppColors.slate500,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      color: AppColors.slate400,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Transform.scale(
            scale: 0.75,
            child: Switch.adaptive(
              value: value,
              activeTrackColor: AppColors.black80,
              activeThumbColor: AppColors.white,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
