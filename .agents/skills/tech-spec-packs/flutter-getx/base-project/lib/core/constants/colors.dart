import 'package:flutter/material.dart';

class AppColors {
  /// Primary actions in the web UI use `bg-black/80`.
  static final primary = black80;
  static const background = slate50;
  static const shadow = Colors.black38;
  static const black = Colors.black;
  static const white = Colors.white;
  static final white70 = Colors.white.withValues(alpha: 0.7);
  static final white90 = Colors.white.withValues(alpha: 0.9);
  static const border = slate200;
  static final black60 = Colors.black.withValues(alpha: 0.6);
  static final black70 = Colors.black.withValues(alpha: 0.7);
  static final black80 = Colors.black.withValues(alpha: 0.8);

  static const slate50 = Color(0xFFF8FAFC);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate300 = Color(0xFFCBD5E1);
  static const slate400 = Color(0xFF94A3B8);
  static const slate500 = Color(0xFF64748B);
  static const slate600 = Color(0xFF475569);
  static const slate700 = Color(0xFF334155);
  static const slate800 = Color(0xFF1E293B);
  /// Soft slate800 wash for non-working day columns (lighter than hour past band).
  static const nonWorkingDayFill = Color(0x0C1E293B);
  /// Calendar grid lines (day/hour/tree) — same as goal day-calendar row lines.
  static const dayColumnDivider = slate100;
  static const slate900 = Color(0xFF0F172A);
  static const indigo500 = Color(0xFF6366F1);
  static const violet600 = Color(0xFF7C3AED);
  static const violet500 = Color(0xFF8B5CF6);
  static const yellow50 = Color(0xFFFEFCE8);
  static const yellow300 = Color(0xFFFDE047);
  static const orange200 = Color(0xFFFED7AA);
  static const orange300 = Color(0xFFFDAA74);
  static const emerald300 = Color(0xFF6EE7B7);
  static const emerald600 = Color(0xFF059669);
  static const error = Color.fromARGB(255, 219, 50, 50);
}
