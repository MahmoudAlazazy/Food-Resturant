import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Floating five item navigation bar.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    required this.currentIndex,
    required this.onTap,
    this.cartBadge = 0,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int cartBadge;

  static const List<_NavItem> _items = <_NavItem>[
    _NavItem(Icons.home_outlined, Icons.home, AppStrings.navHome),
    _NavItem(Icons.explore_outlined, Icons.explore, AppStrings.navExplore),
    _NavItem(Icons.favorite_border, Icons.favorite, AppStrings.navFavorites),
    _NavItem(
      Icons.shopping_cart_outlined,
      Icons.shopping_cart,
      AppStrings.navCart,
    ),
    _NavItem(Icons.person_outline, Icons.person, AppStrings.navProfile),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        height: AppSizes.bottomNavHeight,
        decoration: const BoxDecoration(
          color: AppColors.surfaceBar,
          borderRadius: AppRadii.xlRadius,
        ),
        child: Row(
          children: <Widget>[
            for (int index = 0; index < _items.length; index++)
              Expanded(
                child: _NavItemView(
                  item: _items[index],
                  selected: index == currentIndex,
                  badgeCount: index == 3 ? cartBadge : 0,
                  onTap: () => onTap(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItemView extends StatelessWidget {
  const _NavItemView({
    required this.item,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? AppColors.primary : AppColors.textPrimary;
    final Color labelColor =
        selected ? AppColors.primary : AppColors.textSecondary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Icon(
                selected ? item.activeIcon : item.icon,
                size: AppSizes.navIcon,
                color: color,
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -6,
                  right: -10,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 17),
                    height: 17,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: AppRadii.pillRadius,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$badgeCount',
                      style: AppTypography.navLabel.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.black,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            item.label,
            style: AppTypography.navLabel.copyWith(color: labelColor),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.activeIcon, this.label);

  final IconData icon;
  final IconData activeIcon;
  final String label;
}
