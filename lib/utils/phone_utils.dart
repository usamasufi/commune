class PhoneUtils {
  const PhoneUtils._();

  /// "+92 302-0888268", "0302 0888268", "3020888268" -> "923020888268".
  /// Returns '' if it isn't a 12-digit Pakistani number.
  static String normalize(String input) {
    var n = input.replaceAll(RegExp(r'\D'), '');
    if (n.isEmpty) return '';
    if (n.startsWith('0')) {
      n = '92${n.substring(1)}';
    } else if (!n.startsWith('92')) {
      n = '92$n';
    }
    return n.length == 12 ? n : '';
  }

  /// "923020888268" -> "+92 302 0888268". Anything else is returned as is.
  static String display(String normalized) => normalized.length == 12
      ? '+${normalized.substring(0, 2)} ${normalized.substring(2, 5)} ${normalized.substring(5)}'
      : normalized;
}
