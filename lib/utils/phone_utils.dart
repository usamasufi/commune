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
}
