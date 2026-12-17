import '../../../../core/constants/app_assets.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/local_profile_data.dart';

/// Takes the identity from the API and keeps the app's own menu rows.
class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository(this._client);

  final ApiClient _client;

  @override
  Future<UserProfile> fetchProfile() async {
    final Map<String, dynamic> json = await _client.get('/auth/me');
    const UserProfile fallback = LocalProfileData.profile;
    return UserProfile(
      name: json['name'] as String? ?? fallback.name,
      city: json['city'] as String? ?? fallback.city,
      phone: json['phone'] as String? ?? '',
      avatar: AppAssets.avatar,
      entries: fallback.entries,
    );
  }

  @override
  Future<void> savePhone(String phone) async {
    await _client.patch('/auth/me', <String, dynamic>{'phone': phone});
  }
}
