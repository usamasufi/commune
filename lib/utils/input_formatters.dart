import 'package:flutter/services.dart';

/// Allows partial typing: "abc", "abc@", "abc@gmail.com".
class EmailFormatter extends TextInputFormatter {
  static final _regExp = RegExp(r'^[a-zA-Z0-9._%+-]*(@[a-zA-Z0-9.-]*)?$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return _regExp.hasMatch(newValue.text) ? newValue : oldValue;
  }
}

/// Keeps "+92" prefix, accepts 10 digits after it.
/// Handles pasted "0302...", "+92 302...", "92302...".
class PkPhoneFormatter extends TextInputFormatter {
  static const _prefix = '+92';
  static const _maxDigits = 10;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text.trim();

    // User is backspacing into the prefix.
    if (_prefix.startsWith(raw)) {
      return const TextEditingValue(
        text: _prefix,
        selection: TextSelection.collapsed(offset: 3),
      );
    }

    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('92')) {
      digits = digits.substring(2);
    } else if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    if (digits.length > _maxDigits) digits = digits.substring(0, _maxDigits);

    final text = '$_prefix$digits';
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
