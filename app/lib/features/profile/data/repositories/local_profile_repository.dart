import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/local_profile_data.dart';

class LocalProfileRepository implements ProfileRepository {
  const LocalProfileRepository();

  @override
  Future<UserProfile> fetchProfile() async => LocalProfileData.profile;
}
