import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Widget customField(
  BuildContext context, {
  required String hintText,
  required TextEditingController controller,
  TextInputType? kType,
  TextCapitalization? textCapitliz,
  bool? isObscure,
  bool? isReadOnly,
  List<TextInputFormatter>? inputFormatters,
  Function(String)? onSubmitted,
  void Function()? onTap,
  String? errorText,
  Widget? suffixIcon,
  Widget? preefixIcon,
}) {
  return TextField(
    keyboardType: kType,
    controller: controller,
    textCapitalization: textCapitliz ?? TextCapitalization.none,
    style: TextTheme.of(context).bodyMedium,
    statesController: WidgetStatesController(),
    obscureText: isObscure ?? false,
    readOnly: isReadOnly ?? false,
    inputFormatters: inputFormatters,
    onSubmitted: onSubmitted,
    onTap: onTap,
    strutStyle: StrutStyle(fontSize: 14, fontWeight: FontWeight.w500),
    decoration: InputDecoration(
      prefixIcon: preefixIcon,
      suffixIcon: suffixIcon,
      hintText: hintText,
      errorText: errorText,
    ),
  );
}