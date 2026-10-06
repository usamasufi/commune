import 'package:flutter/material.dart';

/// Spacing scale. Use together with [GapX]:
///
///     AppSpacing.lg.vGap   // SizedBox(height: 16)
///     AppSpacing.sm.hGap   // SizedBox(width: 8)
///
/// For evenly spaced children prefer `Column(spacing: ...)` / `Row(spacing: ...)`.
abstract final class AppSpacing {
  // On-scale values.
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double huge = 48;

  // Off-scale values the app already used. Kept so the UI stays pixel-identical;
  // fold them into the scale above once the design is signed off.
  static const double s6 = 6;
  static const double s10 = 10;
  static const double s20 = 20;
}

/// Corner radii.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 50;

  // Off-scale values the app already used (see [AppSpacing]).
  static const double r10 = 10;
  static const double r20 = 20;
}

/// Reusable paddings.
abstract final class AppInsets {
  static const EdgeInsets authScreen = EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 5,
  );
}

/// `16.vGap` / `AppSpacing.md.hGap` instead of `SizedBox(...)`.
extension GapX on num {
  SizedBox get vGap => SizedBox(height: toDouble());
  SizedBox get hGap => SizedBox(width: toDouble());
}
