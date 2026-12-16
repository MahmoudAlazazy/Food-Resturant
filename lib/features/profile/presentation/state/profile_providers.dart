import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/get_profile.dart';

final getProfileUseCaseProvider = Provider<GetProfile>(
  (ref) => GetProfile(ref.watch(profileRepositoryProvider)),
);

final profileProvider = FutureProvider<UserProfile>(
  (ref) => ref.watch(getProfileUseCaseProvider)(),
);
