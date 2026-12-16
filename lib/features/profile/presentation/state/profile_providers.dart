import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/get_profile.dart';

final getProfileUseCaseProvider = Provider<GetProfile>(
  (ref) => GetProfile(ref.watch(profileRepositoryProvider)),
);

final profileProvider = FutureProvider<UserProfile>((ref) async {
  if (!ref.watch(signedInProvider)) {
    throw const DataFailure('Sign in to see your account.');
  }
  return ref.watch(getProfileUseCaseProvider)();
});
