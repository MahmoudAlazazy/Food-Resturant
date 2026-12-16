import '../entities/user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile> fetchProfile();

  /// Saves the phone number the kitchen calls before an order goes out.
  Future<void> savePhone(String phone);
}
