import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppStyles {
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color grey = Colors.grey;
  static const Color blue = Colors.blue;
  static const Color red = Colors.red;
  static const Color transparent = Colors.transparent;

  // 🖋️ Text Styles
  static final TextStyle heading = GoogleFonts.poppins(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: black,
  );

  static final TextStyle subHeading = GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: black,
  );

  static final TextStyle body = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: black,
  );

  static final TextStyle bodyGrey = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: grey,
  );

  static final TextStyle small = GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: black,
  );

  static final TextStyle smallGrey = GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: grey,
  );
}
