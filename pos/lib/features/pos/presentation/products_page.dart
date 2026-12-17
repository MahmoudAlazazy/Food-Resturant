import 'package:material_ui/material_ui.dart';

import '../domain/catalog.dart';
import '../domain/catalog_actions.dart';
import 'catalog_model.dart';
import 'pos_shell.dart';
import 'pos_style.dart';

class PageHeading extends StatelessWidget {
  const PageHeading(
    this.title,
    this.subtitle,
    this.icon, {
    super.key,
    this.action,
    this.leading,
  });
  final String title, subtitle;
  final IconData icon;
  final Widget? action, leading;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Row(
      children: [
        Container(
          width: 62,
          height: 62,
          decoration: surface(radius: 17),
          child: Center(child: leading ?? Icon(icon, color: green, size: 45)),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                  letterSpacing: -.6,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(color: muted, fontSize: 14),
              ),
            ],
          ),
        ),
        if (action != null) ...[const SizedBox(width: 8), action!],
      ],
    ),
  );
}

class ProductsPage extends StatelessWidget {
  const ProductsPage(
    this.model, {
    super.key,
    required this.add,
    required this.view,
    required this.edit,
    required this.remove,
    required this.export,
  });
  final CatalogModel model;
  final VoidCallback add, export;
  final ValueChanged<Product> view, edit, remove;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 910
            ? 4
            : width >= 560
            ? 2
            : 1;
        final cardWidth = (width - 32 - (columns - 1) * 10) / columns;
        final imageHeight = ((cardWidth - 2) / 2).clamp(70.0, 180.0);
        final gridSize = imageHeight + (columns == 4 ? 132.0 : 112.0);
        final children = [
          PageHeading(
            'Products Management',
            'Manage your menu products',
            Icons.inventory_2_outlined,
            leading: const PosMark(size: 54),
            action: width < 520
                ? null
                : GreenButton('Add New Product', Icons.add, add),
          ),
          if (width < 520)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: GreenButton('Add New Product', Icons.add, add),
              ),
            ),
          _Filters(model, export, compact: width < 820),
          const SizedBox(height: 12),
          if (model.loading && model.catalog == null)
            const Padding(
              padding: EdgeInsets.all(54),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (model.error != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: surface(),
              child: Row(
                children: [
                  Expanded(child: Text(model.error!)),
                  TextButton(onPressed: model.load, child: const Text('Retry')),
                ],
              ),
            ),
          if (model.catalog != null && model.visible.isEmpty)
            Padding(
              padding: const EdgeInsets.all(28),
              child: Center(
                child: Text(
                  !model.isAdmin && model.status == ProductStatus.inactive
                      ? 'Sign in as admin to view inactive products.'
                      : 'No products match these filters.',
                ),
              ),
            ),
          if (model.visible.isNotEmpty && model.listMode)
            for (final p in model.visible)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: _ProductRow(
                  p,
                  model.imageUrl(p.image),
                  () => view(p),
                  () => edit(p),
                  () => remove(p),
                ),
              ),
          if (model.visible.isNotEmpty && !model.listMode)
            GridView.builder(
              shrinkWrap: true,
              primary: false,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: model.visible.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: gridSize,
              ),
              itemBuilder: (context, index) {
                final p = model.visible[index];
                return _ProductCard(
                  p,
                  model.imageUrl(p.image),
                  () => view(p),
                  () => edit(p),
                  () => remove(p),
                  imageHeight: imageHeight,
                );
              },
            ),
          if (model.catalog != null) _Pager(model),
        ];
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        );
      },
    ),
  );
}

class _Filters extends StatelessWidget {
  const _Filters(this.model, this.export, {required this.compact});
  final CatalogModel model;
  final VoidCallback export;
  final bool compact;

  Widget _select<T>(
    IconData icon,
    T value,
    Map<T, String> choices,
    ValueChanged<T?> change,
  ) => DecoratedBox(
    decoration: surface(radius: 17),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 20,
            color: icon == Icons.toggle_on_rounded ? green : ink,
          ),
          const SizedBox(width: 7),
          DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              onChanged: change,
              items: [
                for (final entry in choices.entries)
                  DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value, overflow: TextOverflow.ellipsis),
                  ),
              ],
              isDense: true,
              style: const TextStyle(
                fontSize: 13,
                color: ink,
                fontWeight: FontWeight.w700,
                fontFamily: 'DMSans',
              ),
              icon: const Padding(
                padding: EdgeInsets.only(left: 10),
                child: Icon(Icons.keyboard_arrow_down, size: 18),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final category = SizedBox(
      height: 42,
      child: _select(Icons.sell_outlined, model.category ?? '', {
        '': 'All Categories',
        for (final item in model.catalog?.categories ?? const <MenuCategory>[])
          item.id: item.name,
      }, (value) => model.setCategory(value == '' ? null : value)),
    );
    final status = SizedBox(
      height: 42,
      child: _select(
        Icons.toggle_on_rounded,
        model.status,
        {
          ProductStatus.all: 'All Status',
          ProductStatus.active: 'Active',
          ProductStatus.inactive: 'Inactive',
        },
        (value) {
          if (value != null) model.setStatus(value);
        },
      ),
    );
    final layout = Container(
      height: 42,
      decoration: surface(radius: 15, color: pale),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _mode(
            Icons.grid_view_rounded,
            'Grid view',
            !model.listMode,
            () => model.setListMode(false),
          ),
          _mode(
            Icons.format_list_bulleted,
            'List view',
            model.listMode,
            () => model.setListMode(true),
          ),
        ],
      ),
    );
    final exportControl = TextButton.icon(
      onPressed: model.catalog == null ? null : export,
      icon: const Icon(Icons.download_outlined, size: 20),
      label: const Text('Export'),
      style: TextButton.styleFrom(
        foregroundColor: ink,
        backgroundColor: const Color(0xFFEDF7F2),
        minimumSize: const Size(99, 42),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
    final search = ProductSearch(model);
    if (compact) {
      return Column(
        children: [
          search,
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 7,
              children: [category, status, layout, exportControl],
            ),
          ),
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: surface(radius: 19, color: const Color(0xFFFBFCFE)),
      child: Row(
        children: [
          category,
          const SizedBox(width: 13),
          status,
          const SizedBox(width: 13),
          Expanded(child: search),
          const SizedBox(width: 13),
          layout,
          const SizedBox(width: 13),
          exportControl,
        ],
      ),
    );
  }

  Widget _mode(IconData icon, String label, bool active, VoidCallback tap) =>
      IconButton(
        onPressed: tap,
        tooltip: label,
        icon: Icon(icon, size: 21),
        style: IconButton.styleFrom(
          backgroundColor: active ? green : Colors.transparent,
          foregroundColor: active ? Colors.white : ink,
          minimumSize: const Size(50, 41),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
}

class ProductImage extends StatelessWidget {
  const ProductImage(this.image, {super.key, this.framed = false});
  final String image;
  final bool framed;
  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(image);
    const fallback = ColoredBox(
      color: Color(0xFFF2F6F3),
      child: Center(
        child: Icon(Icons.restaurant, color: Color(0xFF67A284), size: 32),
      ),
    );
    final picture = uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
        ? Image.network(
            image,
            fit: framed ? BoxFit.contain : BoxFit.cover,
            width: double.infinity,
            excludeFromSemantics: true,
            webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
            errorBuilder: (_, _, _) => fallback,
          )
        : fallback;
    return framed
        ? ColoredBox(
            color: const Color(0xFFF7F8FA),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 218),
                  child: AspectRatio(
                    aspectRatio: 16 / 10,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: picture,
                    ),
                  ),
                ),
              ),
            ),
          )
        : picture;
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard(
    this.p,
    this.image,
    this.view,
    this.edit,
    this.remove, {
    required this.imageHeight,
  });
  final Product p;

  /// The photograph already resolved against the API origin.
  final String image;
  final double imageHeight;
  final VoidCallback view, edit, remove;
  @override
  Widget build(BuildContext context) => Container(
    decoration: surface(),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: imageHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ProductImage(image),
              Positioned(top: 9, right: 9, child: StatusBadge(p.active)),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 7, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    letterSpacing: -.3,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: _Price(p.price)),
                    if (p.ratingCount > 0) _Rating(p),
                  ],
                ),
                const SizedBox(height: 8),
                _ProductActions(view, edit, remove),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _Price extends StatelessWidget {
  const _Price(this.price);
  final int price;
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(
      '$price EGP',
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w900,
        color: green,
        letterSpacing: -.35,
      ),
    ),
  );
}

class _Rating extends StatelessWidget {
  const _Rating(this.p);
  final Product p;
  @override
  Widget build(BuildContext context) {
    final reviews = p.ratingCount < 1000
        ? '${p.ratingCount}'
        : '${(p.ratingCount / 1000).toStringAsFixed(p.ratingCount % 1000 == 0 ? 0 : 1)}k';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: Color(0xFFF8BC22), size: 20),
        const SizedBox(width: 3),
        Text(
          p.rating.toStringAsFixed(1),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: 3),
        Text('($reviews)', style: const TextStyle(fontSize: 11, color: muted)),
      ],
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow(this.p, this.image, this.view, this.edit, this.remove);
  final Product p;

  /// The photograph already resolved against the API origin.
  final String image;
  final VoidCallback view, edit, remove;
  @override
  Widget build(BuildContext context) => Container(
    decoration: surface(),
    padding: const EdgeInsets.all(9),
    child: LayoutBuilder(
      builder: (_, size) {
        return Column(
          children: [
            Row(
              children: [
                SizedBox(
                  width: 60,
                  height: 50,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: ProductImage(image),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      _Price(p.price),
                    ],
                  ),
                ),
                StatusBadge(p.active),
                if (size.maxWidth > 565) ...[
                  const SizedBox(width: 18),
                  SizedBox(
                    width: 220,
                    child: _ProductActions(view, edit, remove),
                  ),
                ],
              ],
            ),
            if (size.maxWidth <= 565)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _ProductActions(view, edit, remove),
              ),
          ],
        );
      },
    ),
  );
}

class _ProductActions extends StatelessWidget {
  const _ProductActions(this.view, this.edit, this.remove);
  final VoidCallback view, edit, remove;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      _action(Icons.remove_red_eye_outlined, 'View', view),
      const SizedBox(width: 4),
      _action(Icons.edit_outlined, 'Edit', edit),
      const SizedBox(width: 4),
      _action(Icons.delete_outline, 'Delete', remove),
    ],
  );
  Widget _action(IconData icon, String label, VoidCallback tap) => Expanded(
    child: Tooltip(
      message: label,
      child: TextButton(
        onPressed: tap,
        style: TextButton.styleFrom(
          backgroundColor: pale,
          foregroundColor: ink,
          minimumSize: const Size(0, 35),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Pager extends StatelessWidget {
  const _Pager(this.model);
  final CatalogModel model;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 13),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 8,
      children: [
        Text(
          'Showing ${model.start} – ${model.end} of ${model.count} products',
          style: const TextStyle(fontSize: 13, color: ink),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _button(
              icon: Icons.chevron_left,
              label: 'Previous page',
              onTap: model.page > 0
                  ? () => model.setPage(model.page - 1)
                  : null,
            ),
            for (int p = 0; p < model.pageCount; p++)
              if ((model.page - p).abs() <= 2)
                _button(
                  label: '${p + 1}',
                  selected: p == model.page,
                  onTap: () => model.setPage(p),
                ),
            _button(
              icon: Icons.chevron_right,
              label: 'Next page',
              onTap: model.page + 1 < model.pageCount
                  ? () => model.setPage(model.page + 1)
                  : null,
            ),
          ],
        ),
      ],
    ),
  );
  Widget _button({
    required String label,
    IconData? icon,
    bool selected = false,
    VoidCallback? onTap,
  }) => Padding(
    padding: const EdgeInsets.only(left: 5),
    child: TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: selected ? green : Colors.white,
        foregroundColor: selected ? Colors.white : ink,
        disabledBackgroundColor: Colors.white,
        minimumSize: const Size(35, 35),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: const BorderSide(color: line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: icon == null
          ? Text(label)
          : Tooltip(message: label, child: Icon(icon, size: 21)),
    ),
  );
}
