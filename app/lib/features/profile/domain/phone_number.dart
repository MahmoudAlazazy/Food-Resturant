/// The number the kitchen calls before an order goes out.
abstract final class PhoneNumber {
  /// The digits a mobile in Egypt starts with, after the leading zero.
  static final RegExp _egyptian = RegExp(r'^1[0125]\d{8}$');

  /// The number as it should be stored, or null when it is not a mobile.
  ///
  /// Accepts 01012345678, 1012345678, +201012345678 and 201012345678, with
  /// spaces or dashes anywhere, and keeps the local 0-prefixed form.
  static String? normalize(String raw) {
    final String cleaned = raw.replaceAll(RegExp(r'[\s\-()]'), '');
    String digits = cleaned;
    if (digits.startsWith('+20')) {
      digits = digits.substring(3);
    } else if (digits.startsWith('0020')) {
      digits = digits.substring(4);
    } else if (digits.startsWith('20') && digits.length == 12) {
      digits = digits.substring(2);
    }
    if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    if (!_egyptian.hasMatch(digits)) {
      return null;
    }
    return '0$digits';
  }
}
