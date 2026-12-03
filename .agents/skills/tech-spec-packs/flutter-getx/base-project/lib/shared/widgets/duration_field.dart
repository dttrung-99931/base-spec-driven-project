import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_getx_base/core/constants/colors.dart';

enum AppDurationUnit { minute, hour, day }

/// Amount + min/hour/day unit tabs. Null [value] means optional / unset.
class AppDurationField extends StatefulWidget {
  const AppDurationField({
    super.key,
    required this.dayMinutes,
    required this.onChanged,
    this.value,
    this.allowEmpty = false,
    this.focusNode,
    this.fontSize = 12,
    this.fieldWidth = 72,
    this.trailing,
    this.onEditingStarted,
  });

  /// Length of one "day" unit in minutes (working day).
  final int dayMinutes;
  final int? value;
  final ValueChanged<int?> onChanged;
  final bool allowEmpty;
  final FocusNode? focusNode;
  final double fontSize;
  final double fieldWidth;
  final Widget? trailing;

  /// Called on unit pointer-down so parents can suppress blur-commit
  /// before the text field loses focus.
  final VoidCallback? onEditingStarted;

  @override
  State<AppDurationField> createState() => _AppDurationFieldState();
}

class _AppDurationFieldState extends State<AppDurationField> {
  late final TextEditingController _controller;
  late final FocusNode _focus;
  var _ownsFocus = false;
  var _unit = AppDurationUnit.minute;

  @override
  void initState() {
    super.initState();
    _ownsFocus = widget.focusNode == null;
    _focus = widget.focusNode ?? FocusNode();
    _unit = _bestUnit(widget.value ?? 0);
    _controller = TextEditingController(text: _amountText(widget.value));
    _focus.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant AppDurationField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_focus.hasFocus) return;
    if (oldWidget.value != widget.value ||
        oldWidget.dayMinutes != widget.dayMinutes) {
      _unit = _bestUnit(widget.value ?? 0);
      _controller.text = _amountText(widget.value);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChanged);
    if (_ownsFocus) _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  List<AppDurationUnit> get _units {
    final day = widget.dayMinutes < 15 ? 24 * 60 : widget.dayMinutes;
    return [
      AppDurationUnit.minute,
      if (day >= 60) AppDurationUnit.hour,
      AppDurationUnit.day,
    ];
  }

  AppDurationUnit _bestUnit(int minutes) {
    final day = widget.dayMinutes < 15 ? 24 * 60 : widget.dayMinutes;
    if (minutes >= day && minutes % day == 0) return AppDurationUnit.day;
    if (minutes >= 60 && minutes % 60 == 0) return AppDurationUnit.hour;
    return AppDurationUnit.minute;
  }

  int? _minutesFromField() {
    final raw = _controller.text.trim();
    if (raw.isEmpty) return widget.allowEmpty ? null : 0;
    final amount = int.tryParse(raw) ?? 0;
    if (amount <= 0) return widget.allowEmpty ? null : 0;
    final day = widget.dayMinutes < 15 ? 24 * 60 : widget.dayMinutes;
    return switch (_unit) {
      AppDurationUnit.minute => amount,
      AppDurationUnit.hour => amount * 60,
      AppDurationUnit.day => amount * day,
    };
  }

  String _amountText(int? minutes) {
    if (minutes == null || minutes <= 0) return '';
    final day = widget.dayMinutes < 15 ? 24 * 60 : widget.dayMinutes;
    final raw = switch (_unit) {
      AppDurationUnit.minute => minutes,
      AppDurationUnit.hour => (minutes / 60).round(),
      AppDurationUnit.day => (minutes / day).round(),
    };
    final amount = raw < 1 ? 1 : raw;
    return '$amount';
  }

  String _unitLabel(AppDurationUnit unit) => switch (unit) {
        AppDurationUnit.minute => 'minutes_short'.tr,
        AppDurationUnit.hour => 'duration_hour'.tr,
        AppDurationUnit.day => 'duration_day'.tr,
      };

  void _emit() => widget.onChanged(_minutesFromField());

  void _onFocusChanged() {
    if (!_focus.hasFocus) _emit();
  }

  void _onUnitTap(AppDurationUnit next) {
    final minutes = _minutesFromField() ?? 0;
    setState(() {
      _unit = next;
      _controller.text = _amountText(minutes > 0 ? minutes : null);
    });
    _focus.requestFocus();
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final units = _units;
    final unit = units.contains(_unit) ? _unit : units.first;
    return Row(
      children: [
        SizedBox(
          width: widget.fieldWidth,
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: TextStyle(
              color: AppColors.slate800,
              fontSize: widget.fontSize,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: widget.allowEmpty ? 'duration_optional'.tr : null,
              hintStyle: TextStyle(
                color: AppColors.slate400,
                fontSize: widget.fontSize,
                fontWeight: FontWeight.w400,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: AppColors.slate200),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: AppColors.slate200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: AppColors.slate400),
              ),
            ),
            textInputAction: TextInputAction.done,
            onChanged: (_) => _emit(),
            onSubmitted: (_) => _focus.unfocus(),
          ),
        ),
        for (final entry in units)
          Listener(
            behavior: HitTestBehavior.opaque,
            // Suppress parent blur-commit before the text field loses focus.
            onPointerDown: (_) => widget.onEditingStarted?.call(),
            child: GestureDetector(
              onTap: () => _onUnitTap(entry),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Text(
                  _unitLabel(entry),
                  style: TextStyle(
                    fontSize: widget.fontSize,
                    fontWeight:
                        entry == unit ? FontWeight.w700 : FontWeight.w500,
                    color:
                        entry == unit ? AppColors.slate800 : AppColors.slate400,
                    decoration:
                        entry == unit ? TextDecoration.underline : null,
                  ),
                ),
              ),
            ),
          ),
        if (widget.trailing != null) ...[
          const SizedBox(width: 8),
          Expanded(child: widget.trailing!),
        ],
      ],
    );
  }
}
