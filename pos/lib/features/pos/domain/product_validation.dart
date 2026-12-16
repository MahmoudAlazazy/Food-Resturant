class ProductValidation {
  const ProductValidation._();

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter a product name';
    if (text.length > 80) return 'Use at most 80 characters';
    return null;
  }

  static String? id(String? value) =>
      RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$').hasMatch(value?.trim() ?? '')
      ? null
      : 'Use lowercase letters, numbers and hyphens';

  static String? price(String? value) => (int.tryParse(value ?? '') ?? 0) > 0
      ? null
      : 'Enter a positive whole-number price';

  static String? description(String? value) =>
      (value?.trim().length ?? 0) > 400 ? 'Use at most 400 characters' : null;

  static String? image(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return 'Enter a valid HTTPS URL';
    }
    return null;
  }
}
