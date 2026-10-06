import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/utils/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

extension SnackExtension on BuildContext {
  void showSnackBar(String message) async {
    // ignore: unnecessary_this
    final colors = this.colors;
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        backgroundColor: colors.snackbarBg,
        content: Text(
          message,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: colors.onSnackbar,
          ),
        ),
      ),
    );
  }
}
