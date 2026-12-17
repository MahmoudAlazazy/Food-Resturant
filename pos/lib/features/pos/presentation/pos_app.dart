import 'package:material_ui/material_ui.dart';

import '../domain/catalog.dart';
import 'catalog_model.dart';
import 'categories_page.dart';
import 'login_page.dart';
import 'orders_page.dart';
import 'pos_shell.dart';
import 'pos_style.dart';
import 'product_forms.dart';
import 'products_page.dart';
import 'settings_page.dart';

class PosApp extends StatelessWidget {
  const PosApp({
    super.key,
    required this.model,
    required this.export,
    required this.fullScreen,
  });
  final CatalogModel model;
  final ValueChanged<String> export;
  final VoidCallback fullScreen;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Madar POS',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'DMSans',
      colorScheme: ColorScheme.fromSeed(
        seedColor: green,
        primary: green,
        onSurface: ink,
        surface: Colors.white,
      ),
    ),
    onGenerateInitialRoutes: (path) => [_route(RouteSettings(name: path))],
    onGenerateRoute: _route,
  );

  Route<void> _route(RouteSettings route) {
    final raw = route.name ?? managePath;
    final path = raw == '/' || raw == '/dashboard' ? managePath : raw;
    return PageRouteBuilder<void>(
      settings: route,
      transitionDuration: const Duration(milliseconds: 140),
      transitionsBuilder: (_, value, _, child) =>
          FadeTransition(opacity: value, child: child),
      pageBuilder: (_, _, _) => _PosScreen(path, model, fullScreen, export),
    );
  }
}

/// Where to send the owner back to after signing in.
String? _afterSignIn;

class _PosScreen extends StatelessWidget {
  const _PosScreen(this.path, this.model, this.fullScreen, this.export);
  final String path;
  final CatalogModel model;
  final VoidCallback fullScreen;
  final ValueChanged<String> export;

  @override
  Widget build(BuildContext context) {
    void navigate(String next) {
      // Same-path navigation still has to rebuild: signing in on a protected
      // page replaces the login form with the page it guards.
      Navigator.of(context).pushReplacementNamed(next);
    }

    bool ensureAdmin() {
      if (model.isAdmin) return true;
      _afterSignIn = path;
      navigate('/login');
      return false;
    }
    Future<void> edit(Product p) async {
      if (!ensureAdmin()) return;
      navigate('$managePath/edit/${Uri.encodeComponent(p.id)}');
    }

    Future<void> remove(Product p) async {
      if (!ensureAdmin()) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Delete product?'),
          content: Text(
            'Remove ${p.name} from the menu? This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade800,
              ),
              child: const Text('Delete product'),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
      await _mutate(context, () => model.remove(p), 'Product deleted.');
    }

    void view(Product p) => showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(p.name),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 170,
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: ProductImage(p.image),
                  ),
                ),
                const SizedBox(height: 15),
                StatusBadge(p.active),
                const SizedBox(height: 10),
                Text(
                  '${p.price} EGP',
                  style: const TextStyle(
                    color: green,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (p.ratingCount > 0)
                  Text(
                    '${p.rating.toStringAsFixed(1)} / 5 · ${p.ratingCount} reviews',
                  ),
                if (p.description.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(p.description),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(dialog);
              if (!ensureAdmin()) return;
              await _mutate(
                context,
                () => model.toggle(p),
                p.active ? 'Product deactivated.' : 'Product activated.',
              );
            },
            child: Text(p.active ? 'Deactivate' : 'Activate'),
          ),
        ],
      ),
    );

    final Widget child;
    if (path == managePath) {
      child = ProductsPage(
        model,
        add: () => navigate(addPath),
        view: view,
        edit: edit,
        remove: remove,
        export: () => export(model.export()),
      );
    } else if (path == '/login' || path == '/signup') {
      child = LoginPage(
        model,
        startInSignUp: path == '/signup',
        onDone: () => navigate(_afterSignIn ?? managePath),
      );
    } else if (path == addPath) {
      child = model.isAdmin
          ? ProductFormPage(
              model,
              done: () => navigate(managePath),
              back: () => navigate(managePath),
            )
          : LoginPage(model, onDone: () => navigate(addPath));
    } else if (path.startsWith('$managePath/edit/')) {
      final id = Uri.decodeComponent(
        path.substring('$managePath/edit/'.length),
      );
      // The catalog may still be loading when this page opens, so the lookup
      // runs inside a listener and re-runs once it arrives.
      child = ListenableBuilder(
        listenable: model,
        builder: (context, _) {
          Product? product;
          for (final item in model.catalog?.products ?? const <Product>[]) {
            if (item.id == id) product = item;
          }
          if (product == null) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: surface(),
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      model.catalog == null
                          ? 'Loading the catalog…'
                          : 'That product is not in the catalog.',
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => navigate(managePath),
                      child: const Text('Back to Products'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (!model.isAdmin) {
            return LoginPage(model, onDone: () => navigate(path));
          }
          return ProductFormPage(
            model,
            product: product,
            done: () => navigate(managePath),
            back: () => navigate(managePath),
          );
        },
      );
    } else if (path == '/orders') {
      child = model.isAdmin
          ? OrdersPage(model)
          : LoginPage(model, onDone: () => navigate(path));
    } else if (path == '/settings') {
      child = model.isAdmin
          ? SettingsPage(
              model,
              signOut: () {
                model.signOut();
                navigate('/login');
              },
            )
          : LoginPage(model, onDone: () => navigate(path));
    } else if (path == '/categories') {
      child = CategoriesPage(
        model,
        signIn: () async => ensureAdmin(),
        showProducts: (categoryId) {
          model.setCategory(categoryId);
          navigate(managePath);
        },
      );
    } else {
      final page = pages[path];
      child = SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeading(
              page?.$1 ?? 'Page not found',
              'Madar POS workspace',
              page?.$2 ?? Icons.search_off,
            ),
            Container(
              decoration: surface(),
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    page == null
                        ? 'This page does not exist.'
                        : '${page.$1} is not connected yet.',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 19,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => navigate(managePath),
                    child: const Text('Back to Products'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return PosShell(
      path: path,
      model: model,
      navigate: navigate,
      signIn: ensureAdmin,
      fullScreen: fullScreen,
      child: child,
    );
  }

  Future<void> _mutate(
    BuildContext context,
    Future<void> Function() operation,
    String done,
  ) async {
    String result = done;
    try {
      await operation();
    } on CatalogFailure catch (e) {
      result = e.message;
    } on Object {
      result = 'The change could not be saved. Try again.';
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(result)));
    }
  }
}
