import 'package:flutter/material.dart';
import 'package:flutter_getx_base/core/constants/colors.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';

/// Text/dot colors for derived goal status badges.
extension GoalStatusEx on GoalStatus {
  Color get color => switch (this) {
        GoalStatus.active => AppColors.orange300,
        GoalStatus.completed => AppColors.emerald600,
        GoalStatus.inactive => AppColors.slate400,
      };
}
