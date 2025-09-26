import 'package:commune/res/styles/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppStyles.white,
    primaryColor: AppStyles.black,
    colorScheme: ColorScheme.light(
      primary: AppStyles.black,
      secondary: AppStyles.grey,
      surface: AppStyles.white,
    ),

    // 🖋️ Global Font
    textTheme: TextTheme(
      headlineLarge: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: AppStyles.black,
      ),
      headlineMedium: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppStyles.black,
      ),
      headlineSmall: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: AppStyles.black,
      ),
      bodyLarge: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: AppStyles.black,
      ),
      bodyMedium: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: AppStyles.black,
      ),
      bodySmall: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: AppStyles.black,
      ),
      labelLarge: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppStyles.white,
      ),
    ),

    // 🟦 AppBar
    appBarTheme: AppBarTheme(
      backgroundColor: AppStyles.white,
      surfaceTintColor: AppStyles.white,
      elevation: 0,
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppStyles.black,
      ),
      iconTheme: const IconThemeData(color: AppStyles.black),
    ),

    // 🔲 Input Fields
    inputDecorationTheme: InputDecorationThemeData(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppStyles.grey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppStyles.black),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppStyles.black, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppStyles.red),
      ),
      prefixIconColor: AppStyles.black,
      suffixIconColor: AppStyles.black,
      hintStyle: GoogleFonts.poppins(
        color: AppStyles.grey,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
      ),
      errorStyle: GoogleFonts.poppins(
        color: AppStyles.red,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
      ),

      iconColor: AppStyles.black,
    ),
    // inputDecorationTheme: InputDecorationTheme(
    //   filled: true,
    //   fillColor: AppStyles.white,
    //   hintStyle: GoogleFonts.poppins(color: AppStyles.grey, fontSize: 14),
    //   border: OutlineInputBorder(
    //     borderRadius: BorderRadius.circular(12),
    //     borderSide: const BorderSide(color: AppStyles.grey),
    //   ),
    //   focusedBorder: OutlineInputBorder(
    //     borderRadius: BorderRadius.circular(12),
    //     borderSide: const BorderSide(color: AppStyles.black, width: 1.5),
    //   ),
    // ),

    // 🟢 Buttons
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(AppStyles.white),
        backgroundColor: WidgetStateProperty.all(AppStyles.black),
        textStyle: WidgetStateProperty.all(
          GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        minimumSize: WidgetStateProperty.all(Size(double.infinity, 52)),
      ),
    ),

    // 🔘 Chips
    chipTheme: ChipThemeData(
      backgroundColor: AppStyles.grey.withValues(alpha: 0.1),
      labelStyle: GoogleFonts.poppins(color: AppStyles.black),
      selectedColor: AppStyles.black,
      secondaryLabelStyle: GoogleFonts.poppins(color: AppStyles.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),

    // 🗂️ Cards
    cardTheme: CardThemeData(
      color: AppStyles.white,
      elevation: 2,
      margin: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),

    // 🔔 SnackBar
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppStyles.black,
      contentTextStyle: GoogleFonts.poppins(color: AppStyles.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),

    // 📌 Icons
    iconTheme: const IconThemeData(color: AppStyles.black),
  );
}
