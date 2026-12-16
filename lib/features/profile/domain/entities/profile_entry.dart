/// Icon of a profile menu row, mapped to a Material icon by the presentation
/// layer.
enum ProfileEntryIcon { orders, addresses, payment, offers, help, favorites, cart, logOut }

/// One row of the profile menu.
class ProfileEntry {
  const ProfileEntry({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final ProfileEntryIcon icon;
}
