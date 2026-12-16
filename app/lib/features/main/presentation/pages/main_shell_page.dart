import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import '../../../cart/presentation/state/cart_providers.dart';
import '../../../catalog/presentation/state/catalog_providers.dart';
import '../../../explore/presentation/pages/explore_page.dart';
import '../../../favorites/presentation/pages/favorites_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../main_tab.dart';

/// Hosts the five tabs and the floating bottom navigation.
class MainShellPage extends ConsumerStatefulWidget {
  const MainShellPage({this.initialTab = MainTab.home, super.key});

  final MainTab initialTab;

  @override
  ConsumerState<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends ConsumerState<MainShellPage> {
  late int _index = widget.initialTab.index;

  @override
  void initState() {
    super.initState();
    // Nothing inside the tabs opens without a session. The saved session is
    // read asynchronously at launch, so the check waits for that read instead
    // of bouncing a signed in shopper back to the sign in screen.
    ref.listenManual<AuthState>(
      authControllerProvider,
      (AuthState? previous, AuthState next) {
        if (!next.restoring && !next.isSignedIn) {
          _toLogin();
        }
      },
      fireImmediately: true,
    );
  }

  void _toLogin() {
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (Route<dynamic> route) => false,
    );
  }

  void _goHome() => setState(() => _index = MainTab.home.index);

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = <Widget>[
      const HomePage(),
      const ExplorePage(),
      FavoritesPage(onBack: _goHome),
      CartPage(onBack: _goHome),
      const ProfilePage(),
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _index,
        cartBadge: ref.watch(cartValueProvider).itemCount,
        onTap: _selectTab,
      ),
    );
  }

  /// Coming back to Explore shows what was already loaded and refreshes it in
  /// the background, so the tab never restarts with a spinner.
  void _selectTab(int index) {
    setState(() => _index = index);
    if (MainTab.values[index] == MainTab.explore) {
      ref.read(exploreFeedProvider.notifier).refresh();
    }
  }
}
