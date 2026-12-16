import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import '../../../explore/presentation/pages/explore_page.dart';
import '../../../favorites/presentation/pages/favorites_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../main_tab.dart';

/// Hosts the five tabs and the floating bottom navigation.
class MainShellPage extends StatefulWidget {
  const MainShellPage({this.initialTab = MainTab.home, super.key});

  final MainTab initialTab;

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  late int _index = widget.initialTab.index;

  static const List<Widget> _tabs = <Widget>[
    HomePage(),
    ExplorePage(),
    FavoritesPage(),
    CartPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _index,
        onTap: (int index) => setState(() => _index = index),
      ),
    );
  }
}
