import 'package:material_ui/material_ui.dart';

import 'catalog_model.dart';
import 'pos_style.dart';

const managePath = '/products';
const addPath = '/products/add';
const pages = <String, (String, IconData)>{
  '/categories': ('Categories', Icons.sell_outlined),
  '/orders': ('Orders', Icons.shopping_bag_outlined),
  '/history': ('History', Icons.schedule),
  '/feedback': ('Feedback', Icons.chat_bubble_outline_rounded),
  '/reports': ('Reports', Icons.bar_chart_outlined),
  '/settings': ('Settings', Icons.settings_outlined),
  '/payment-details': ('Payment Details', Icons.credit_card_outlined),
  '/customization': ('Customization', Icons.palette_outlined),
};

class PosShell extends StatelessWidget {
  const PosShell({
    super.key,
    required this.path,
    required this.model,
    required this.child,
    required this.navigate,
    required this.signIn,
    required this.fullScreen,
  });
  final String path;
  final CatalogModel model;
  final Widget child;
  final ValueChanged<String> navigate;
  final VoidCallback signIn, fullScreen;
  @override
  Widget build(BuildContext context) => Scaffold(
    drawer: MediaQuery.sizeOf(context).width < 1010
        ? Drawer(
            width: 252,
            backgroundColor: const Color(0xFFFCFDFE),
            child: SafeArea(
              child: Builder(
                builder: (drawerContext) => _Sidebar(path, (next) {
                  Scaffold.of(drawerContext).closeDrawer();
                  navigate(next);
                }, signedIn: model.isAdmin),
              ),
            ),
          )
        : null,
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF2F5FA), Color(0xFFE8F5EE), Color(0xFFE0F9E8)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, size) {
          final wide = size.maxWidth >= 1010;
          return Stack(
            children: [
              Padding(
                padding: EdgeInsets.all(wide ? 18 : 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (wide)
                        SizedBox(
                          width: 224,
                          child: _Sidebar(
                            path,
                            navigate,
                            signedIn: model.isAdmin,
                          ),
                        ),
                      if (wide)
                        const VerticalDivider(width: 1, thickness: 1, color: line),
                      Expanded(
                        child: ColoredBox(
                          color: const Color(0xFFF5F7FB),
                          child: Column(
                            children: [
                              _TopBar(
                                model,
                                navigate,
                                signIn,
                                fullScreen,
                                wide: wide,
                                path: path,
                              ),
                              Expanded(child: child),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Which build this tab is running, so a screenshot can be tied to
              // a commit instead of a guess.
              Positioned(
                right: 26,
                bottom: 10,
                child: IgnorePointer(
                  child: Text(
                    const String.fromEnvironment('BUILD_STAMP', defaultValue: 'build dev'),
                    style: const TextStyle(fontSize: 9.5, color: Color(0xFF8B96A6), fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar(
    this.model,
    this.navigate,
    this.signIn,
    this.fullScreen, {
    required this.wide,
    required this.path,
  });
  final CatalogModel model;
  final ValueChanged<String> navigate;
  final VoidCallback signIn, fullScreen;
  final bool wide;
  final String path;
  @override
  Widget build(BuildContext context) => Container(
    height: 65,
    padding: const EdgeInsets.symmetric(horizontal: 18),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: line)),
    ),
    child: Row(
      children: [
        if (!wide)
          IconButton(
            tooltip: 'Open sidebar',
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(Icons.menu_rounded),
          ),
        Expanded(
          child: model.isAdmin
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 445),
                    child: ProductSearch(
                      model,
                      compact: true,
                      categories: path == '/categories',
                      onSearch: () {
                        if (path != managePath && path != '/categories') {
                          navigate(managePath);
                        }
                      },
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 14),
        if (model.isAdmin) _OrderBell(model, navigate: navigate),
        const SizedBox(width: 4),
        ListenableBuilder(
          listenable: model,
          builder: (_, _) => PopupMenuButton<String>(
            tooltip: 'Restaurant session',
            onSelected: (value) {
              if (value == 'in') {
                signIn();
              } else {
                model.signOut();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: model.isAdmin ? 'out' : 'in',
                child: Text(model.isAdmin ? 'Sign out' : 'Sign in'),
              ),
            ],
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 7),
              decoration: BoxDecoration(
                color: pale,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: mint,
                    child: Icon(
                      model.isAdmin
                          ? Icons.verified_user_outlined
                          : Icons.person_outline,
                      color: green,
                      size: 18,
                    ),
                  ),
                  if (wide) ...[
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 150),
                      child: Text(
                        model.account?.restaurantName ?? 'Sign in',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Icon(Icons.expand_more, size: 17),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (wide)
          IconButton(
            tooltip: 'Full screen',
            onPressed: fullScreen,
            icon: const Icon(Icons.fullscreen, size: 22),
          ),
      ],
    ),
  );
}

class ProductSearch extends StatefulWidget {
  const ProductSearch(
    this.model, {
    super.key,
    this.compact = false,
    this.categories = false,
    this.onSearch,
  });
  final CatalogModel model;
  final bool compact, categories;
  final VoidCallback? onSearch;
  @override
  State<ProductSearch> createState() => _ProductSearchState();
}

class _ProductSearchState extends State<ProductSearch> {
  late final TextEditingController _text = TextEditingController(text: _value);
  String get _value =>
      widget.categories ? widget.model.categorySearch : widget.model.search;
  late final FocusNode _focus = FocusNode();
  @override
  void initState() {
    super.initState();
    widget.model.addListener(_sync);
  }

  void _sync() {
    if (!_focus.hasFocus && _text.text != _value) {
      _text.text = _value;
    }
  }

  @override
  void dispose() {
    widget.model.removeListener(_sync);
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: TextField(
      key: ValueKey(widget.compact ? 'top-search' : 'catalog-search'),
      controller: _text,
      focusNode: _focus,
      onChanged: widget.categories
          ? widget.model.setCategorySearch
          : widget.model.setSearch,
      onSubmitted: (_) => widget.onSearch?.call(),
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        hintText: widget.categories
            ? (widget.compact
                  ? 'Search for categories...'
                  : 'Search categories...')
            : (widget.compact
                  ? 'Search for products...'
                  : 'Search products...'),
        hintStyle: const TextStyle(color: muted),
        isDense: true,
        filled: true,
        fillColor: pale,
        prefixIcon: const Icon(Icons.search, size: 21, color: muted),
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: green),
        ),
      ),
    ),
  );
}

class _Sidebar extends StatelessWidget {
  const _Sidebar(this.path, this.navigate, {this.signedIn = true});
  final String path;
  final ValueChanged<String> navigate;

  /// A signed-out POS has no pages to offer, so the menu is not drawn at all.
  final bool signedIn;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFFFCFDFE),
    child: LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(17, 16, 17, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.circle, color: Color(0xFFF04444), size: 14),
                  SizedBox(width: 7),
                  Icon(Icons.circle, color: Color(0xFFFFC544), size: 14),
                  SizedBox(width: 7),
                  Icon(Icons.circle, color: Color(0xFF65C854), size: 14),
                ],
              ),
              const SizedBox(height: 26),
              const Padding(
                padding: EdgeInsets.only(left: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    PosMark(size: 42, wheel: true),
                    SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Madar',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                            height: 1,
                            color: green,
                          ),
                        ),
                        Text(
                          'POS',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                            height: 1.12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 19),
              if (signedIn) ...[
                const SizedBox(height: 3),
                _link(
                  managePath,
                  'Products',
                  Icons.inventory_2_outlined,
                  parent: true,
                ),
                const SizedBox(height: 3),
                _link(
                  addPath,
                  'Add Product',
                  Icons.add_circle_outline,
                  child: true,
                ),
                const SizedBox(height: 3),
                _link(
                  managePath,
                  'Manage Products',
                  Icons.list_alt_outlined,
                  child: true,
                ),
                const SizedBox(height: 3),
                for (final entry in pages.entries.skip(1))
                  _link(entry.key, entry.value.$1, entry.value.$2),
              ],
              const SizedBox(height: 8),
              Container(
                decoration: surface(radius: 16, color: const Color(0xFFF0F5F7)),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: constraints.maxHeight < 785 ? 68 : 113,
                      child: Image.asset(
                        'assets/pos/food-promo.webp',
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(13, 8, 13, 0),
                      child: Text(
                        'Delicious food\nfaster service',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(13, 2, 3, 3),
                      child: Row(
                        children: [
                          Container(
                            width: 15,
                            height: 6,
                            decoration: BoxDecoration(
                              color: green,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.circle,
                            size: 7,
                            color: Color(0xFFDCE3EC),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.circle,
                            size: 7,
                            color: Color(0xFFDCE3EC),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Manage products',
                            onPressed: () => navigate(managePath),
                            icon: const Icon(Icons.chevron_right, color: green),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

  Widget _link(
    String value,
    String label,
    IconData icon, {
    bool child = false,
    bool parent = false,
  }) {
    final selected = parent ? path.startsWith('/products') : path == value;
    return Padding(
      padding: EdgeInsets.only(left: child ? 6 : 0),
      child: Material(
        color: selected
            ? mint
            : (child && path.startsWith('/products')
                  ? const Color(0xFFF0FBF1)
                  : Colors.transparent),
        borderRadius: BorderRadius.circular(child ? 12 : 17),
        child: InkWell(
          onTap: () => navigate(value),
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: child ? 34 : 39,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  parent
                      ? const PosMark(size: 22)
                      : Icon(
                          icon,
                          size: child ? 19 : 22,
                          color: selected || child ? green : ink,
                        ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        color: selected && parent ? green : ink,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (parent)
                    Icon(
                      Icons.expand_more,
                      size: 17,
                      color: selected ? green : muted,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The bell in the header: the merchant's own orders that still need work,
/// taken from the same counts the Orders tabs show.
class _OrderBell extends StatelessWidget {
  const _OrderBell(this.model, {required this.navigate});
  final CatalogModel model;
  final ValueChanged<String> navigate;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final waiting = model.counts.preparing + model.counts.onTheWay;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            tooltip: waiting == 0
                ? 'No orders waiting'
                : '$waiting orders waiting',
            onPressed: () => showDialog<void>(
              context: context,
              builder: (dialog) => AlertDialog(
                title: const Text('Orders'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      waiting == 0
                          ? 'No orders are waiting right now.'
                          : '$waiting orders are waiting to be finished.',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    for (final row in [
                      ('Preparing', model.counts.preparing),
                      ('On the way', model.counts.onTheWay),
                      ('Delivered', model.counts.delivered),
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Expanded(child: Text(row.$1)),
                            Text(
                              '${row.$2}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialog),
                    child: const Text('Close'),
                  ),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(dialog);
                      navigate('/orders');
                    },
                    child: const Text('View orders'),
                  ),
                ],
              ),
            ),
            icon: const Icon(Icons.notifications_none_rounded, size: 25),
          ),
          if (waiting > 0)
            Positioned(
              right: 7,
              top: 7,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0453B),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$waiting',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
