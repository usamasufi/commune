import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// `Obx(() => AppTextField(errorText: error.errorOrNull))`
extension RxStringError on RxString {
  String? get errorOrNull => value.isEmpty ? null : value;
}

/// App-wide text field. Look and feel come from the theme's
/// `inputDecorationTheme`, so there is nothing to style here.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.hintText,
    required this.controller,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.readOnly = false,
    this.inputFormatters,
    this.onSubmitted,
    this.onTap,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
  });

  final String hintText;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final bool readOnly;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final String? errorText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      keyboardType: keyboardType,
      controller: controller,
      textCapitalization: textCapitalization,
      style: TextTheme.of(context).bodyMedium,
      obscureText: obscureText,
      readOnly: readOnly,
      inputFormatters: inputFormatters,
      onSubmitted: onSubmitted,
      onTap: onTap,
      strutStyle: const StrutStyle(fontSize: 14, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        hintText: hintText,
        errorText: errorText,
      ),
    );
  }
}