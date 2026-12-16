import 'profile_entry.dart';

/// The signed-in user and the rows of their profile menu.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.city,
    this.phone = '',
    required this.avatar,
    required this.entries,
  });

  final String name;
  final String city;
  final String phone;
  final String avatar;
  final List<ProfileEntry> entries;
}
