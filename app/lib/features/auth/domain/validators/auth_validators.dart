/// Reason a form field was refused. The presentation layer turns it into copy.
enum FieldError {
  required,
  invalidEmail,
  invalidPhone,
  weakPassword,
  mismatch,
  invalidCode,
}

/// Pure validation rules shared by every auth form.
abstract final class AuthValidators {
  static final RegExp _email = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  static final RegExp _phone = RegExp(r'^\+?[0-9]{8,15}$');
  static final RegExp _hasLetter = RegExp('[A-Za-z]');
  static final RegExp _hasDigit = RegExp('[0-9]');
  static final RegExp _code = RegExp(r'^[0-9]{6}$');

  static const int minPasswordLength = 8;
  static const int codeLength = 6;

  static FieldError? name(String value) =>
      value.trim().isEmpty ? FieldError.required : null;

  static FieldError? email(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      return FieldError.required;
    }
    return _email.hasMatch(trimmed) ? null : FieldError.invalidEmail;
  }

  static FieldError? phone(String value) {
    final String trimmed = value.trim().replaceAll(' ', '');
    if (trimmed.isEmpty) {
      return FieldError.required;
    }
    return _phone.hasMatch(trimmed) ? null : FieldError.invalidPhone;
  }

  /// The phone is optional at sign up. An order needs it, so the app asks for
  /// it from the profile before checkout.
  static FieldError? optionalPhone(String value) =>
      value.trim().isEmpty ? null : phone(value);

  static FieldError? password(String value) {
    if (value.isEmpty) {
      return FieldError.required;
    }
    final bool strong =
        value.length >= minPasswordLength &&
        _hasLetter.hasMatch(value) &&
        _hasDigit.hasMatch(value);
    return strong ? null : FieldError.weakPassword;
  }

  static FieldError? confirmPassword(String value, String original) {
    if (value.isEmpty) {
      return FieldError.required;
    }
    return value == original ? null : FieldError.mismatch;
  }

  static FieldError? code(String value) =>
      _code.hasMatch(value.trim()) ? null : FieldError.invalidCode;
}
