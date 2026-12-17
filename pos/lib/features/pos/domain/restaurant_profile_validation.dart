/// The rules the Settings form applies before it talks to the API. They mirror
/// what PATCH /restaurant/profile accepts, so a valid form never comes back
/// with a server error the owner could have been told about locally.
class RestaurantProfileValidation {
  const RestaurantProfileValidation._();

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter the restaurant name';
    if (text.length > 60) return 'Use at most 60 characters';
    return null;
  }

  static String? address(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter the address';
    if (text.length > 120) return 'Use at most 120 characters';
    return null;
  }

  static String? deliveryFee(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter the fee';
    final amount = int.tryParse(text);
    if (amount == null || amount < 0) return 'Whole pounds only';
    return null;
  }

  static String? deliveryMinutes(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter the minutes';
    final minutes = int.tryParse(text);
    if (minutes == null || minutes < 1 || minutes > 240) {
      return '1 to 240 minutes';
    }
    return null;
  }
}
