import 'package:commune/res/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Short, theme-aware shortcuts: `context.colors.accent`, `context.text.bodySmall`.
extension ThemeX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get cs => theme.colorScheme;
  TextTheme get text => theme.textTheme;
  AppColors get colors => theme.extension<AppColors>()!;
}
