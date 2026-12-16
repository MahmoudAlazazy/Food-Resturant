import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/profile_entry.dart';
import '../../domain/entities/user_profile.dart';

abstract final class LocalProfileData {
  static const UserProfile profile = UserProfile(
    name: AppStrings.profileName,
    city: AppStrings.profileCity,
    avatar: AppAssets.avatar,
    entries: <ProfileEntry>[
      ProfileEntry(
        id: 'my-orders',
        label: AppStrings.myOrders,
        icon: ProfileEntryIcon.orders,
      ),
      ProfileEntry(
        id: 'addresses',
        label: AppStrings.addresses,
        icon: ProfileEntryIcon.addresses,
      ),
      ProfileEntry(
        id: 'payment-methods',
        label: AppStrings.paymentMethods,
        icon: ProfileEntryIcon.payment,
      ),
      ProfileEntry(
        id: 'offers',
        label: AppStrings.offers,
        icon: ProfileEntryIcon.offers,
      ),
      ProfileEntry(
        id: 'help',
        label: AppStrings.help,
        icon: ProfileEntryIcon.help,
      ),
      ProfileEntry(
        id: 'favorites',
        label: AppStrings.favorites,
        icon: ProfileEntryIcon.favorites,
      ),
      ProfileEntry(
        id: 'cart',
        label: AppStrings.cart,
        icon: ProfileEntryIcon.cart,
      ),
    ],
  );
}
