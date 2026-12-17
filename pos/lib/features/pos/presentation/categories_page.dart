import 'package:material_ui/material_ui.dart';

import '../data/local_image_picker.dart';
import '../domain/catalog.dart';
import '../domain/catalog_actions.dart';
import '../domain/product_validation.dart';
import 'catalog_model.dart';
import 'pos_shell.dart';
import 'pos_style.dart';
import 'products_page.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage(
    this.model, {
    super.key,
    required this.signIn,
    required this.showProducts,
    required this.importMenu,
  });
  final CatalogModel model;
  final Future<bool> Function() signIn;
  final ValueChanged<String> showProducts;

  /// Opens the paper-menu importer. A merchant with a printed menu has no
  /// reason to type every section and dish by hand.
  final VoidCallback importMenu;
  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  static const pageSize = 8;
  final _formAnchor = GlobalKey();
  final _nameFocus = FocusNode();
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _image = TextEditingController(),
      _description = TextEditingController();
  MenuCategory? _selected;
  String? _error;
  bool _active = true, _busy = false, _list = false, _uploading = false;
  ProductStatus _filter = ProductStatus.all;
  int _page = 0;
  CatalogModel get model => widget.model;

  @override
  void dispose() {
    _name.dispose();
    _image.dispose();
    _description.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _select(MenuCategory? row, {bool reveal = false}) {
    setState(() {
      _selected = row;
      _name.text = row?.name ?? '';
      _image.text = row?.image ?? '';
      _description.text = row?.description ?? '';
      _active = row?.active ?? true;
      _error = null;
    });
    if (reveal) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final anchor = _formAnchor.currentContext;
        if (anchor != null) {
          Scrollable.ensureVisible(
            anchor,
            duration: const Duration(milliseconds: 280),
          );
        }
        _nameFocus.requestFocus();
      });
    }
  }

  Future<void> _save() async {
    if (_busy || !(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (!await widget.signIn()) return;
      if (!mounted) return;
      final slug = CatalogActions.slug(_name.text);
      final id =
          _selected?.id ??
          'cat-${slug.isEmpty ? DateTime.now().microsecondsSinceEpoch : slug}';
      await model.saveCategory(
        CategoryDraft(
          id,
          _name.text.trim(),
          _selected?.icon ?? 'food',
          _image.text.trim(),
          _description.text.trim(),
          _active,
        ),
        editing: _selected != null,
      );
      if (mounted) {
        _select(null);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Category saved.')));
      }
    } on CatalogFailure catch (error) {
      if (mounted) {
        setState(
          () => _error = error.fields.values.isEmpty
              ? error.message
              : error.fields.values.join(' · '),
        );
      }
    } on Object {
      if (mounted) {
        setState(() => _error = 'Could not save the category. Try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(MenuCategory category) async {
    if (!await widget.signIn() || !mounted) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete category?'),
        content: Text(
          'Remove ${category.name}? Categories with products must be emptied first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete category'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    String message = 'Category deleted.';
    try {
      await model.removeCategory(category);
      if (mounted && _selected?.id == category.id) _select(null);
    } on CatalogFailure catch (error) {
      message = error.message;
    } on Object {
      message = 'Could not delete the category. Try again.';
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => LayoutBuilder(
      builder: (context, size) {
        final desktop = size.maxWidth >= 930;
        final narrow = size.maxWidth < 570;
        final data = model.catalog;
        final categories = data?.categories ?? <MenuCategory>[];
        final productCount = data?.products
            .where(
              (product) => categories.any(
                (category) => category.id == product.categoryId,
              ),
            )
            .length;
        final active = data == null
            ? null
            : categories.where((category) => category.active).length;
        final add = GreenButton(
          'Add New Category',
          Icons.add,
          () => _select(null, reveal: true),
        );
        final stats = <(String, int?, IconData, Color)>[
          (
            'Total Categories',
            data == null ? null : categories.length,
            Icons.grid_view_rounded,
            green,
          ),
          (
            'Active Categories',
            active,
            Icons.check_circle_rounded,
            const Color(0xFF1478D7),
          ),
          (
            'Inactive Categories',
            active == null ? null : categories.length - active,
            Icons.pause_rounded,
            const Color(0xFFE17A1A),
          ),
          (
            'Products in Categories',
            productCount,
            Icons.restaurant,
            const Color(0xFF8245BF),
          ),
        ];
        final list = _categoryList(
          categories,
          columns: desktop
              ? 4
              : narrow
              ? 1
              : 2,
          narrow: narrow,
        );
        final form = SizedBox(key: _formAnchor, child: _categoryForm(data));
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeading(
                'Categories Management',
                'Organize your menu categories',
                Icons.sell_rounded,
                action: narrow ? null : add,
              ),
              if (narrow)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: add,
                  ),
                ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: stats.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: desktop ? 4 : 2,
                  mainAxisSpacing: 9,
                  crossAxisSpacing: 9,
                  mainAxisExtent: 82,
                ),
                itemBuilder: (_, i) => _metric(stats[i]),
              ),
              const SizedBox(height: 12),
              _ImportBanner(onTap: widget.importMenu),
              const SizedBox(height: 12),
              if (desktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: list),
                    const SizedBox(width: 12),
                    SizedBox(width: 280, child: form),
                  ],
                )
              else ...[
                list,
                const SizedBox(height: 12),
                form,
              ],
            ],
          ),
        );
      },
    ),
  );

  /// Neutral stat card: plain surface, plain label, plain number.
  Widget _metric((String, int?, IconData, Color) stat) => Container(
    decoration: surface(color: Colors.white),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          stat.$1,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          stat.$2?.toString() ?? '–',
          style: const TextStyle(
            fontSize: 25,
            height: 1.2,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );

  Widget _categoryList(
    List<MenuCategory> categories, {
    required int columns,
    required bool narrow,
  }) {
    final query = model.categorySearch.trim().toLowerCase();
    final matched = categories
        .where(
          (row) =>
              row.name.toLowerCase().contains(query) &&
              (_filter == ProductStatus.all ||
                  row.active == (_filter == ProductStatus.active)),
        )
        .toList();
    final pages = matched.isEmpty ? 1 : (matched.length / pageSize).ceil();
    final page = _page.clamp(0, pages - 1);
    final visible = matched.skip(page * pageSize).take(pageSize).toList();
    final filters = Wrap(
      spacing: 4,
      runSpacing: 5,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: narrow ? 149 : 186,
          child: ProductSearch(model, categories: true),
        ),
        PopupMenuButton<ProductStatus>(
          tooltip: 'Filter categories',
          onSelected: (choice) => setState(() {
            _filter = choice;
            _page = 0;
          }),
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: ProductStatus.all,
              child: Text('All statuses'),
            ),
            PopupMenuItem(value: ProductStatus.active, child: Text('Active')),
            PopupMenuItem(
              value: ProductStatus.inactive,
              child: Text('Inactive'),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: surface(radius: 14, color: pale),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.filter_alt_outlined, color: green, size: 18),
                Text(
                  _filter == ProductStatus.all
                      ? 'Filter'
                      : _filter == ProductStatus.active
                      ? 'Active'
                      : 'Inactive',
                ),
                const Icon(Icons.expand_more, size: 15),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: 'Grid view',
          visualDensity: VisualDensity.compact,
          onPressed: () => setState(() => _list = false),
          style: IconButton.styleFrom(
            backgroundColor: !_list ? green : pale,
            foregroundColor: !_list ? Colors.white : ink,
          ),
          icon: const Icon(Icons.grid_view_rounded, size: 17),
        ),
        IconButton(
          tooltip: 'List view',
          visualDensity: VisualDensity.compact,
          onPressed: () => setState(() => _list = true),
          style: IconButton.styleFrom(
            backgroundColor: _list ? green : pale,
            foregroundColor: _list ? Colors.white : ink,
          ),
          icon: const Icon(Icons.list_rounded, size: 17),
        ),
      ],
    );
    return Container(
      decoration: surface(color: const Color(0xFFFCFDFE)),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 7,
            spacing: 6,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.grid_view_rounded, color: green),
                  SizedBox(width: 8),
                  Text(
                    'Categories List',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              filters,
            ],
          ),
          const SizedBox(height: 9),
          if (model.loading && model.catalog == null)
            const Center(child: CircularProgressIndicator()),
          if (model.error != null)
            Row(
              children: [
                Expanded(child: Text(model.error!)),
                TextButton(onPressed: model.load, child: const Text('Retry')),
              ],
            ),
          if (model.catalog != null && visible.isEmpty)
            const Padding(
              padding: EdgeInsets.all(22),
              child: Text('No categories match this view.'),
            ),
          if (_list)
            for (final row in visible)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: _card(row, asList: true),
              ),
          if (!_list)
            GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: visible.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 197,
              ),
              itemBuilder: (_, index) => _card(visible[index], asList: false),
            ),
          if (model.catalog != null)
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Showing ${matched.isEmpty ? 0 : page * pageSize + 1} – ${page * pageSize + visible.length} of ${matched.length} categories',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Previous categories page',
                        onPressed: page == 0
                            ? null
                            : () => setState(() => _page = page - 1),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Chip(
                        label: Text(
                          '${page + 1}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: green,
                        side: BorderSide.none,
                      ),
                      IconButton(
                        tooltip: 'Next categories page',
                        onPressed: page + 1 >= pages
                            ? null
                            : () => setState(() => _page = page + 1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _card(MenuCategory row, {required bool asList}) {
    final cover = ProductImage(model.categoryImage(row));
    // Same shape as the product card row: three equal targets, even gaps,
    // a fixed height so nothing shrinks or drifts at 390 / 768 / 1312.
    final actions = SizedBox(
      height: 35,
      child: Row(
        children: [
          Expanded(
            child: _cardAction(
              Icons.edit_outlined,
              'Edit',
              mint,
              green,
              () => _select(row, reveal: true),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _cardAction(
              Icons.delete_outline,
              'Delete',
              pale,
              ink,
              () => _remove(row),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(child: _moreAction(row)),
        ],
      ),
    );
    if (asList) {
      return Container(
        decoration: surface(radius: 15),
        padding: const EdgeInsets.all(7),
        child: Wrap(
          spacing: 10,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 58,
              height: 48,
              child: ProductImage(model.categoryImage(row), framed: true),
            ),
            Text(row.name),
            StatusBadge(row.active),
            actions,
          ],
        ),
      );
    }
    return Container(
      decoration: surface(radius: 15),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 110,
            child: Stack(
              fit: StackFit.expand,
              children: [
                cover,
                Positioned(top: 9, right: 9, child: StatusBadge(row.active)),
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
                    row.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      letterSpacing: -.3,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  actions,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryForm(Catalog? data) {
    final metadata = data?.categoryMetadata ?? false;
    InputDecoration decor(String hint) => InputDecoration(
      hintText: hint,
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: line),
      ),
    );
    return Container(
      decoration: surface(),
      padding: const EdgeInsets.all(13),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.sell_rounded, color: green),
                const SizedBox(width: 8),
                Text(
                  _selected == null ? 'Add Category' : 'Edit Category',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            const Text(
              'Category Name *',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 5),
            TextFormField(
              controller: _name,
              focusNode: _nameFocus,
              enabled: !_busy,
              decoration: decor('Enter category name...'),
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Enter a category name'
                  : value!.trim().length > 60
                  ? 'Use at most 60 characters'
                  : null,
            ),
            const SizedBox(height: 14),
            const Text(
              'Category Image',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 5),
            _imageField(metadata),
            const SizedBox(height: 6),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Status',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Switch(
                  value: _active,
                  onChanged: metadata && !_busy
                      ? (value) => setState(() => _active = value)
                      : null,
                ),
                const SizedBox(width: 3),
                Text(_active ? 'Active' : 'Inactive'),
              ],
            ),
            const Text(
              'Description (Optional)',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 5),
            TextFormField(
              controller: _description,
              enabled: metadata && !_busy,
              maxLines: 2,
              validator: ProductValidation.description,
              decoration: decor('Enter category description...'),
            ),
            if (!metadata)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Image URL, status and description need the API update. The category name can be saved now.',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 9),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              alignment: WrapAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: _busy ? null : () => _select(null),
                  icon: const Icon(Icons.refresh, size: 17),
                  label: const Text('Reset'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                  ),
                ),
                FilledButton.icon(
                  onPressed: _busy || data == null ? null : _save,
                  icon: const Icon(Icons.save_outlined, size: 17),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 11),
                  ),
                  label: Text(_busy ? 'Saving…' : 'Save Category'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The same upload the product form uses: pick a file, send it to
  /// /api/uploads and keep the returned URL on the category.
  Widget _imageField(bool metadata) {
    final url = _image.text.trim();
    final enabled = metadata && !_busy && !_uploading;
    if (url.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.all(9),
        decoration: surface(radius: 13, color: const Color(0xFFF7F8FA)),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 120,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ProductImage(url),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: IconButton(
                        tooltip: 'Remove image',
                        onPressed: enabled
                            ? () => setState(() => _image.text = '')
                            : null,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          minimumSize: const Size(28, 28),
                          padding: EdgeInsets.zero,
                        ),
                        icon: const Icon(Icons.close, size: 15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: enabled ? _chooseImage : null,
              icon: const Icon(Icons.image_outlined, size: 17),
              label: const Text('Choose Image'),
              style: TextButton.styleFrom(foregroundColor: green),
            ),
          ],
        ),
      );
    }
    return InkWell(
      onTap: enabled ? _chooseImage : null,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: surface(radius: 13, color: const Color(0xFFF7F8FA)),
        child: Column(
          children: [
            Icon(
              _uploading ? Icons.hourglass_top : Icons.cloud_upload_outlined,
              color: muted,
              size: 34,
            ),
            const SizedBox(height: 8),
            Text(
              _uploading ? 'Uploading…' : 'Drag & drop image here',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const Text(
              'or click to upload',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 11.5),
            ),
            const SizedBox(height: 10),
            DecoratedBox(
              decoration: BoxDecoration(
                color: mint,
                borderRadius: BorderRadius.circular(11),
              ),
              child: TextButton.icon(
                onPressed: enabled ? _chooseImage : null,
                icon: const Icon(Icons.image_outlined, size: 17, color: green),
                label: const Text('Choose Image'),
                style: TextButton.styleFrom(
                  foregroundColor: green,
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _chooseImage() async {
    try {
      final picked = await pickLocalImage();
      if (picked == null || !mounted) return;
      if (picked.bytes.length > 5 * 1024 * 1024) {
        _say('That image is larger than 5MB.');
        return;
      }
      setState(() => _uploading = true);
      try {
        final url = await widget.model.uploadImage(
          picked.bytes,
          picked.name,
          picked.mimeType,
        );
        if (!mounted) return;
        setState(() {
          _image.text = url;
          _uploading = false;
        });
      } on CatalogFailure catch (e) {
        if (!mounted) return;
        setState(() => _uploading = false);
        _say(e.message);
      } on Object {
        if (!mounted) return;
        setState(() => _uploading = false);
        _say('The image could not be uploaded. Try again.');
      }
    } on Object {
      if (mounted) _say('The file chooser could not be opened.');
    }
  }

  void _say(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  Widget _cardAction(
    IconData icon,
    String label,
    Color background,
    Color foreground,
    VoidCallback tap,
  ) => Tooltip(
    message: label,
    child: TextButton(
      onPressed: tap,
      style: TextButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: const Size(0, 35),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _moreAction(MenuCategory row) => PopupMenuButton<String>(
    tooltip: 'More for ${row.name}',
    onSelected: (_) => widget.showProducts(row.id),
    itemBuilder: (_) => const [
      PopupMenuItem(value: 'products', child: Text('Show products')),
    ],
    style: TextButton.styleFrom(
      backgroundColor: pale,
      foregroundColor: ink,
      minimumSize: const Size(0, 38),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    child: const FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.more_horiz, size: 16),
          SizedBox(width: 4),
          Text('More', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    ),
  );
}


/// The way in to the paper-menu importer, on the screen where categories live.
class _ImportBanner extends StatelessWidget {
  const _ImportBanner({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(colors: [Color(0xFFF2FBF5), Color(0xFFE7F7EC)]),
        border: Border.all(color: const Color(0xFFCDEBD8)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13)),
            child: const Icon(Icons.document_scanner_outlined, color: green, size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Import your menu from photos',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 3),
                Text(
                  'Photograph the printed menu and it becomes categories, dishes, sizes and prices.',
                  style: TextStyle(fontSize: 11.5, color: muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: green,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Start',
              style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    ),
  );
}
