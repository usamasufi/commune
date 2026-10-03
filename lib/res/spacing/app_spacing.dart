import 'package:flutter/material.dart';

class AppSpacing {
  // Vertical Spacing
  static const SizedBox v2 = SizedBox(height: 2);
  static const SizedBox v4 = SizedBox(height: 4);
  static const SizedBox v6 = SizedBox(height: 6);
  static const SizedBox v8 = SizedBox(height: 8);
  static const SizedBox v10 = SizedBox(height: 10);
  static const SizedBox v12 = SizedBox(height: 12);
  static const SizedBox v16 = SizedBox(height: 16);
  static const SizedBox v20 = SizedBox(height: 20);
  static const SizedBox v24 = SizedBox(height: 24);
  static const SizedBox v32 = SizedBox(height: 32);
  static const SizedBox v40 = SizedBox(height: 40);
  static const SizedBox v48 = SizedBox(height: 48);
  static const SizedBox v64 = SizedBox(height: 64);

  // Horizontal Spacing
  static const SizedBox h2 = SizedBox(width: 2);
  static const SizedBox h4 = SizedBox(width: 4);
  static const SizedBox h6 = SizedBox(width: 6);
  static const SizedBox h8 = SizedBox(width: 8);
  static const SizedBox h10 = SizedBox(width: 10);
  static const SizedBox h12 = SizedBox(width: 12);
  static const SizedBox h16 = SizedBox(width: 16);
  static const SizedBox h20 = SizedBox(width: 20);
  static const SizedBox h24 = SizedBox(width: 24);
  static const SizedBox h32 = SizedBox(width: 32);
  static const SizedBox h40 = SizedBox(width: 40);
  static const SizedBox h48 = SizedBox(width: 48);
  static const SizedBox h64 = SizedBox(width: 64);

  // Custom builder
  static SizedBox vertical(double height) => SizedBox(height: height);
  static SizedBox horizontal(double width) => SizedBox(width: width);
}
