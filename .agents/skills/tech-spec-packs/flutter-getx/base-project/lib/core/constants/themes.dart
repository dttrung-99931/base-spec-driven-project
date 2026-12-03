// ignore_for_file: unnecessary_late

import 'package:flutter_getx_base/core/constants/colors.dart';
import 'package:flutter_getx_base/core/constants/text_theme_adapter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

ShadThemeData buildLightTheme() {
  return _buildShadTheme(
    brightness: Brightness.light,
    colorScheme: ShadSlateColorScheme.light(
      background: AppColors.slate50,
      foreground: AppColors.slate900,
      card: AppColors.white,
      cardForeground: AppColors.slate900,
      popover: AppColors.white,
      popoverForeground: AppColors.slate900,
      primary: AppColors.primary,
      primaryForeground: AppColors.white,
      secondary: AppColors.slate100,
      secondaryForeground: AppColors.slate800,
      muted: AppColors.slate100,
      mutedForeground: AppColors.slate500,
      accent: AppColors.slate100,
      accentForeground: AppColors.slate900,
      destructive: const Color(0xFFEF4444),
      destructiveForeground: AppColors.white,
      border: AppColors.slate200,
      input: AppColors.slate200,
      ring: AppColors.slate900,
      selection: AppColors.indigo500,
    ),
  );
}

ShadThemeData buildDarkTheme() {
  return _buildShadTheme(
    brightness: Brightness.dark,
    colorScheme: ShadSlateColorScheme.dark(
      background: AppColors.slate900,
      foreground: AppColors.slate50,
      card: AppColors.slate800,
      cardForeground: AppColors.slate50,
      popover: AppColors.slate800,
      popoverForeground: AppColors.slate50,
      primary: AppColors.primary,
      primaryForeground: AppColors.white,
      secondary: AppColors.slate700,
      secondaryForeground: AppColors.slate50,
      muted: AppColors.slate700,
      mutedForeground: AppColors.slate400,
      accent: AppColors.slate700,
      accentForeground: AppColors.slate50,
      border: AppColors.slate700,
      input: AppColors.slate700,
      ring: AppColors.slate200,
      selection: AppColors.indigo500,
    ),
  );
}

ShadThemeData _buildShadTheme({
  required Brightness brightness,
  required ShadColorScheme colorScheme,
}) {
  return ShadThemeData(
    brightness: brightness,
    colorScheme: colorScheme,
    textTheme: ShadTextTheme(
      family: 'Urbanist',
      h1: const TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        color: AppColors.slate900,
      ),
      h2: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: AppColors.slate900,
      ),
      h3: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.slate900,
      ),
      h4: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.slate900,
      ),
      p: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.slate900,
      ),
      large: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.slate900,
      ),
      small: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.slate700,
      ),
      muted: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.slate500,
      ),
      custom: {
        'labelSmall': const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.slate500,
        ),
      },
    ),
    primaryButtonTheme: ShadButtonTheme(
      backgroundColor: AppColors.black80,
      hoverBackgroundColor: AppColors.black70,
      foregroundColor: AppColors.white,
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

late TextTheme _textTheme =
    TextThemeAdapter(ShadTheme.of(Get.context!).textTheme);

TextTheme get textTheme => _textTheme;
