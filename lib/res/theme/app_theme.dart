import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/res/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// One builder for both themes, so light and dark can never drift apart.
/// Component themes read only from [ColorScheme] and [AppColors].
class AppTheme {
  const AppTheme._();

  static final ThemeData light = _build(
    const ColorScheme.light(
      primary: Colors.black,
      secondary: Colors.grey,
      surface: Colors.white,
    ),
    AppColors.light,
  );

  static final ThemeData dark = _build(
    const ColorScheme.dark(
      primary: Colors.white,
      onPrimary: Colors.black,
      secondary: Colors.grey,
      surface: Color(0xFF121212),
      onSurface: Colors.white,
    ),
    AppColors.dark,
  );

  static ThemeData _build(ColorScheme cs, AppColors c) {
    final onSurface = cs.onSurface;

    return ThemeData(
      brightness: cs.brightness,
      scaffoldBackgroundColor: cs.surface,
      primaryColor: cs.primary,
      colorScheme: cs,
      extensions: [c],

      // 🖋️ Global Font
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: onSurface,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        headlineSmall: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: onSurface,
        ),
        bodyLarge: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          color: onSurface,
        ),
        bodyMedium: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: onSurface,
        ),
        bodySmall: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          color: onSurface,
        ),
        labelLarge: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: cs.onPrimary,
        ),
      ),

      // 🟦 AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: cs.surface,
        surfaceTintColor: cs.surface,
        elevation: 0,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: onSurface,
        ),
        iconTheme: IconThemeData(color: onSurface),
      ),

      // 🔲 Input Fields
      inputDecorationTheme: InputDecorationThemeData(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c.iconMuted),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: onSurface),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: onSurface, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c.danger),
        ),
        prefixIconColor: onSurface,
        suffixIconColor: onSurface,
        hintStyle: GoogleFonts.poppins(
          color: c.iconMuted,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
        ),
        errorStyle: GoogleFonts.poppins(
          color: c.danger,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
        ),
        iconColor: onSurface,
      ),

      // 🟢 Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.all(cs.onPrimary),
          backgroundColor: WidgetStateProperty.all(cs.primary),
          textStyle: WidgetStateProperty.all(
            GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          minimumSize: WidgetStateProperty.all(const Size(double.infinity, 52)),
        ),
      ),

      // 🔘 Chips
      chipTheme: ChipThemeData(
        backgroundColor: c.iconMuted.withValues(alpha: 0.1),
        labelStyle: GoogleFonts.poppins(color: onSurface),
        selectedColor: cs.primary,
        secondaryLabelStyle: GoogleFonts.poppins(color: cs.onPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.r10),
        ),
      ),

      // 🗂️ Cards
      cardTheme: CardThemeData(
        color: cs.surface,
        elevation: 2,
        margin: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),

      // 🔔 SnackBar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.snackbarBg,
        contentTextStyle: GoogleFonts.poppins(color: c.onSnackbar),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),

      // 🧭 Bottom navigation
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.accentSoft,
        elevation: 0,
        height: 64,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? c.accent
                : c.iconMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? c.accent
                : c.textMuted,
          ),
        ),
      ),

      // 📌 Icons
      iconTheme: IconThemeData(color: onSurface),
    );
  }
}
