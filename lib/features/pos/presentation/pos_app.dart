import 'package:material_ui/material_ui.dart';

import '../domain/catalog.dart';
import 'catalog_model.dart';
import 'pos_shell.dart';
import 'pos_style.dart';
import 'product_forms.dart';
import 'products_page.dart';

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
    final raw = route.name ?? '/';
    final path = raw == '/' ? managePath : raw;
    return PageRouteBuilder<void>(
      settings: route,
      transitionDuration: const Duration(milliseconds: 140),
      transitionsBuilder: (_, value, _, child) =>
          FadeTransition(opacity: value, child: child),
      pageBuilder: (_, _, _) => _PosScreen(path, model, fullScreen, export),
    );
  }
}

class _PosScreen extends StatelessWidget {
  const _PosScreen(this.path, this.model, this.fullScreen, this.export);
  final String path;
  final CatalogModel model;
  final VoidCallback fullScreen;
  final ValueChanged<String> export;

  @override
  Widget build(BuildContext context) {
    void navigate(String next) {
      if (next != path) Navigator.of(context).pushReplacementNamed(next);
    }

    Future<bool> ensureAdmin() async =>
        model.isAdmin || (await adminSignIn(context, model)) == true;
    Future<void> edit(Product p) async {
      if (!await ensureAdmin() || !context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Edit Product'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: ProductForm(
                model,
                product: p,
                done: () => Navigator.pop(dialog),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }

    Future<void> remove(Product p) async {
      if (!await ensureAdmin() || !context.mounted) return;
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
              if (!await ensureAdmin() || !context.mounted) return;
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
    } else if (path == addPath) {
      child = ListenableBuilder(
        listenable: model,
        builder: (context, _) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageHeading(
                'Add Product',
                'Create a product for your menu',
                Icons.add_box_outlined,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: surface(),
                    child: model.isAdmin
                        ? (model.catalog == null && model.loading
                              ? const Center(child: CircularProgressIndicator())
                              : ProductForm(
                                  model,
                                  done: () => navigate(managePath),
                                ))
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Sign in as the restaurant admin to add products.',
                              ),
                              const SizedBox(height: 12),
                              GreenButton(
                                'Admin sign in',
                                Icons.lock_outline,
                                ensureAdmin,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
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
              path == '/categories'
                  ? 'Browse your menu categories'
                  : 'Madar POS workspace',
              page?.$2 ?? Icons.search_off,
            ),
            if (path == '/categories')
              ListenableBuilder(
                listenable: model,
                builder: (context, _) => Container(
                  decoration: surface(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (model.loading && model.catalog == null)
                        const CircularProgressIndicator(),
                      if (model.error != null)
                        TextButton(
                          onPressed: model.load,
                          child: Text('${model.error} Retry'),
                        ),
                      for (final option
                          in model.catalog?.categories ?? <CatalogOption>[])
                        ListTile(
                          leading: const Icon(
                            Icons.sell_outlined,
                            color: green,
                          ),
                          title: Text(option.name),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            model.setCategory(option.id);
                            navigate(managePath);
                          },
                        ),
                    ],
                  ),
                ),
              )
            else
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
