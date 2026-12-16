import '../../../../core/constants/app_strings.dart';
import '../../domain/validators/auth_validators.dart';

/// Turns a field failure into the copy shown under the field.
String fieldErrorText(FieldError error) {
  return switch (error) {
    FieldError.required => AppStrings.errorRequired,
    FieldError.invalidEmail => AppStrings.errorEmail,
    FieldError.invalidPhone => AppStrings.errorPhone,
    FieldError.weakPassword => AppStrings.errorPassword,
    FieldError.mismatch => AppStrings.errorMismatch,
    FieldError.invalidCode => AppStrings.errorCode,
  };
}
