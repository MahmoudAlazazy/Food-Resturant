import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/local_image_picker.dart';
import '../domain/catalog.dart';
import '../domain/catalog_actions.dart';
import '../domain/product_validation.dart';
import 'catalog_model.dart';
import 'pos_style.dart';
import 'products_page.dart' show PageHeading;

Future<bool?> adminSignIn(BuildContext context, CatalogModel model) =>
    showDialog<bool>(context: context, builder: (_) => _AdminSignIn(model));

class _AdminSignIn extends StatefulWidget {
  const _AdminSignIn(this.model);
  final CatalogModel model;
  @override
  State<_AdminSignIn> createState() => _AdminSignInState();
}

class _AdminSignInState extends State<_AdminSignIn> {
  final password = TextEditingController();
  bool busy = false, hidden = true;
  String? error;
  Future<void> submit() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.model.signIn(password.text);
      if (mounted) Navigator.pop(context, true);
    } on CatalogFailure catch (e) {
      if (mounted) setState(() => error = e.message);
    } on Object {
      if (mounted) setState(() => error = 'Sign-in failed. Try again.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: AlertDialog(
      title: const Text('Admin sign in'),
      content: SizedBox(
        width: 370,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter the restaurant admin password to manage the catalog. This session stays in this browser tab.',
            ),
            const SizedBox(height: 18),
            TextField(
              controller: password,
              autofocus: true,
              obscureText: hidden,
              enableSuggestions: false,
              autocorrect: false,
              enabled: !busy,
              onSubmitted: (_) => submit(),
              decoration: InputDecoration(
                labelText: 'Admin password',
                errorText: error,
                suffixIcon: IconButton(
                  onPressed: () => setState(() => hidden = !hidden),
                  tooltip: hidden ? 'Show password' : 'Hide password',
                  icon: Icon(
                    hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: busy ? null : submit,
          child: Text(busy ? 'Signing in…' : 'Sign in'),
        ),
      ],
    ),
  );
}

const _fieldBorder = Color(0xFFE3E8EF);
const _hintInk = Color(0xFF9AA4B2);
const _noteBg = Color(0xFFFFF7E6);
const _noteLine = Color(0xFFF0DFC0);
const _noteInk = Color(0xFF7A5A10);

/// The Add / Edit product page, built from the owner's reference design.
class ProductFormPage extends StatefulWidget {
  const ProductFormPage(
    this.model, {
    super.key,
    this.product,
    required this.done,
    required this.back,
  });
  final CatalogModel model;
  final Product? product;
  final VoidCallback done, back;
  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final form = GlobalKey<FormState>();
  bool get editing => widget.product != null;

  late final TextEditingController name;
  late final TextEditingController price;
  late final TextEditingController discount;
  late final TextEditingController description;
  late final TextEditingController imageUrl;
  final calories = TextEditingController();
  final prepTime = TextEditingController();

  late String? category;
  late String? restaurant;
  late bool active;
  bool busy = false;
  String? error;
  Map<String, String> fieldErrors = const {};
  LocalImage? picked;
  int version = 0;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    final hasDiscount = p?.oldPrice != null;
    name = TextEditingController(text: p?.name ?? '');
    price = TextEditingController(
      text: p == null ? '' : '${hasDiscount ? p.oldPrice : p.price}',
    );
    discount = TextEditingController(text: hasDiscount ? '${p!.price}' : '');
    description = TextEditingController(text: p?.description ?? '');
    imageUrl = TextEditingController(text: p?.image ?? '');
    category = p?.categoryId;
    restaurant = p?.restaurantId;
    active = p?.active ?? true;
  }

  @override
  void dispose() {
    for (final c in [name, price, discount, description, imageUrl]) {
      c.dispose();
    }
    calories.dispose();
    prepTime.dispose();
    super.dispose();
  }

  String get _slug {
    final slug = CatalogActions.slug(name.text);
    return slug.isEmpty ? 'generated when you save' : slug;
  }

  Future<void> chooseImage() async {
    try {
      final image = await pickLocalImage();
      if (image == null || !mounted) return;
      if (image.size > 5 * 1024 * 1024) {
        setState(() => error = 'That image is larger than 5MB.');
        return;
      }
      setState(() {
        picked = image;
        error = null;
      });
    } on Object {
      if (mounted) {
        setState(() => error = 'The file chooser could not be opened.');
      }
    }
  }

  void clearImage() => setState(() {
    picked = null;
    imageUrl.clear();
  });

  Future<void> submit() async {
    if (busy) return;
    if (!(form.currentState?.validate() ?? false)) return;
    if (widget.model.catalog == null) return;
    final listPrice = int.parse(price.text.trim());
    final discounted = discount.text.trim().isEmpty
        ? null
        : int.parse(discount.text.trim());
    final slug = CatalogActions.slug(name.text);
    final id = editing
        ? widget.product!.id
        : (slug.isEmpty
              ? 'dish-${DateTime.now().millisecondsSinceEpoch}'
              : slug);
    setState(() {
      busy = true;
      error = null;
      fieldErrors = const {};
    });
    try {
      await widget.model.save(
        ProductDraft(
          id: id,
          name: name.text.trim(),
          categoryId: category!,
          restaurantId: restaurant!,
          price: discounted ?? listPrice,
          oldPrice: discounted == null ? null : listPrice,
          description: description.text.trim(),
          image: imageUrl.text.trim(),
          active: active,
        ),
        editing: editing,
      );
      if (mounted) widget.done();
    } on CatalogFailure catch (e) {
      if (mounted) {
        setState(() {
          fieldErrors = e.fields;
          error = e.fields.isEmpty
              ? e.message
              : 'Check the fields marked below.';
        });
      }
    } on Object {
      if (mounted) {
        setState(() => error = 'Could not save the product. Try again.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void resetForm() => setState(() {
    version++;
    final p = widget.product;
    final hasDiscount = p?.oldPrice != null;
    name.text = p?.name ?? '';
    price.text = p == null ? '' : '${hasDiscount ? p.oldPrice : p.price}';
    discount.text = hasDiscount ? '${p!.price}' : '';
    description.text = p?.description ?? '';
    imageUrl.text = p?.image ?? '';
    calories.clear();
    prepTime.clear();
    category = p?.categoryId;
    restaurant = p?.restaurantId;
    active = p?.active ?? true;
    picked = null;
    error = null;
    fieldErrors = const {};
  });

  void clearField(String key) {
    if (fieldErrors.containsKey(key)) {
      setState(() {
        fieldErrors = Map.of(fieldErrors)..remove(key);
        if (fieldErrors.isEmpty) error = null;
      });
    }
  }

  InputDecoration deco({
    String? hint,
    Widget? prefix,
    Widget? suffix,
    String? errorText,
    bool disabled = false,
  }) => InputDecoration(
    isDense: true,
    hintText: hint,
    hintStyle: const TextStyle(color: _hintInk, fontSize: 13.5),
    errorText: errorText,
    prefixIcon: prefix,
    suffixIcon: suffix,
    prefixIconColor: _hintInk,
    suffixIconColor: _hintInk,
    prefixIconConstraints: const BoxConstraints(minWidth: 42),
    suffixIconConstraints: const BoxConstraints(minWidth: 42),
    filled: true,
    fillColor: disabled ? const Color(0xFFF7F8FA) : Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _fieldBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _fieldBorder),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFEDF0F5)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: green, width: 1.4),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFD64545)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFD64545), width: 1.4),
    ),
  );

  Widget label(String text, {bool required = false, bool optional = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Row(
          children: [
            Flexible(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (required)
              const Text(
                ' *',
                style: TextStyle(
                  color: Color(0xFFE0453B),
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
            if (optional) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: mint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Optional',
                  style: TextStyle(
                    color: green,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      );

  Widget card(String title, IconData icon, List<Widget> children) => Container(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
    decoration: surface(radius: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: mint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 15, color: green),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    ),
  );

  Widget pair(bool side, Widget a, Widget b) => side
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: a),
            const SizedBox(width: 14),
            Expanded(child: b),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [a, const SizedBox(height: 14), b],
        );

  Widget toggle(String text, bool value, ValueChanged<bool>? change) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Switch(
        value: value,
        onChanged: change,
        activeThumbColor: Colors.white,
        activeTrackColor: green,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: const Color(0xFFD7DEE7),
      ),
      const SizedBox(width: 6),
      Text(text, style: const TextStyle(fontSize: 13.5)),
    ],
  );

  Widget categoryDot(MenuCategory option) {
    final image = widget.model.categoryImage(option);
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(color: mint, shape: BoxShape.circle),
      clipBehavior: Clip.antiAlias,
      child: image.isEmpty
          ? const Icon(Icons.restaurant, size: 14, color: green)
          : Image.network(
              image,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.restaurant, size: 14, color: green),
            ),
    );
  }

  Widget dropZone() => InkWell(
    onTap: busy ? null : chooseImage,
    borderRadius: BorderRadius.circular(14),
    child: CustomPaint(
      painter: const _DashedBorder(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            const Icon(Icons.cloud_upload_outlined, size: 34, color: _hintInk),
            const SizedBox(height: 10),
            const Text(
              'Drag & drop image here',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            const Text(
              'or click to upload',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: muted),
            ),
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: mint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextButton.icon(
                onPressed: busy ? null : chooseImage,
                icon: const Icon(Icons.image_outlined, size: 18, color: green),
                label: const Text('Choose Image'),
                style: TextButton.styleFrom(
                  foregroundColor: green,
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  minimumSize: const Size(0, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Supported: JPG, PNG, WEBP (Max 5MB)',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: _hintInk),
            ),
          ],
        ),
      ),
    ),
  );

  ImageProvider? previewProvider() {
    if (picked != null) {
      final comma = picked!.dataUrl.indexOf(',');
      if (comma > 0) {
        try {
          return MemoryImage(base64Decode(picked!.dataUrl.substring(comma + 1)));
        } on FormatException {
          return null;
        }
      }
      return null;
    }
    final url = imageUrl.text.trim();
    if (url.isNotEmpty && ProductValidation.image(url) == null) {
      return NetworkImage(url);
    }
    return null;
  }

  Widget previewBox() {
    final provider = previewProvider();
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF7F8FA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _fieldBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: provider == null
                ? const Center(
                    child: Text(
                      'No image',
                      style: TextStyle(fontSize: 12.5, color: _hintInk),
                    ),
                  )
                : Image(
                    image: provider,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Center(
                      child: Text(
                        'Image could not load',
                        style: TextStyle(fontSize: 12, color: _hintInk),
                      ),
                    ),
                  ),
          ),
        ),
        if (provider != null)
          Positioned(
            top: 6,
            right: 6,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              elevation: 1,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: busy ? null : clearImage,
                child: const Padding(
                  padding: EdgeInsets.all(5),
                  child: Icon(Icons.close, size: 15, color: ink),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget banner() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: _noteBg,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _noteLine),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, size: 18, color: _noteInk),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Stock, unit, featured, in stock, calories, prep time and tags are in the design but not saved yet: the catalog API has no fields for them, so they stay disabled.',
            style: TextStyle(fontSize: 12.5, color: _noteInk, height: 1.35),
          ),
        ),
      ],
    ),
  );

  Widget backButton() => DecoratedBox(
    decoration: BoxDecoration(color: mint, borderRadius: BorderRadius.circular(24)),
    child: TextButton.icon(
      onPressed: widget.back,
      icon: const Icon(Icons.arrow_back, size: 17),
      label: const Text('Back to Products'),
      style: TextButton.styleFrom(
        foregroundColor: green,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        minimumSize: const Size(0, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    ),
  );

  Widget informationCard(Catalog catalog, double width) {
    final side = width >= 380;
    return card('Product Information', Icons.info_outline, [
      pair(
        side,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            label('Product Name', required: true),
            TextFormField(
              controller: name,
              enabled: !busy,
              textInputAction: TextInputAction.next,
              decoration: deco(
                hint: 'e.g. Vegetable Burger',
                errorText: fieldErrors['name'],
              ),
              onChanged: (_) {
                clearField('name');
                setState(() {});
              },
              validator: ProductValidation.name,
            ),
            if (!editing)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Product ID: $_slug',
                  style: const TextStyle(fontSize: 11.5, color: _hintInk),
                ),
              ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            label('Category', required: true),
            DropdownButtonFormField<String>(
              initialValue: catalog.categories.any((c) => c.id == category)
                  ? category
                  : null,
              isExpanded: true,
              decoration: deco(errorText: fieldErrors['categoryId']),
              hint: const Text(
                'Select category',
                style: TextStyle(fontSize: 13.5, color: _hintInk),
              ),
              items: [
                for (final option in catalog.categories)
                  DropdownMenuItem(
                    value: option.id,
                    child: Row(
                      children: [
                        categoryDot(option),
                        const SizedBox(width: 9),
                        Flexible(
                          child: Text(
                            option.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              onChanged: busy
                  ? null
                  : (value) {
                      clearField('categoryId');
                      setState(() => category = value);
                    },
              validator: (value) => value == null ? 'Select a category' : null,
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label('Restaurant', required: true),
          DropdownButtonFormField<String>(
            initialValue: catalog.restaurants.any((r) => r.id == restaurant)
                ? restaurant
                : null,
            isExpanded: true,
            decoration: deco(
              prefix: const Icon(Icons.storefront_outlined, size: 18),
              errorText: fieldErrors['restaurantId'],
            ),
            hint: const Text(
              'Select restaurant',
              style: TextStyle(fontSize: 13.5, color: _hintInk),
            ),
            items: [
              for (final option in catalog.restaurants)
                DropdownMenuItem(
                  value: option.id,
                  child: Text(
                    option.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13.5),
                  ),
                ),
            ],
            onChanged: busy
                ? null
                : (value) {
                    clearField('restaurantId');
                    setState(() => restaurant = value);
                  },
            validator: (value) => value == null ? 'Select a restaurant' : null,
          ),
        ],
      ),
      const SizedBox(height: 14),
      pair(
        side,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            label('Price', required: true),
            TextFormField(
              controller: price,
              enabled: !busy,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: deco(
                prefix: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 11),
                  child: Text(
                    'EGP',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: muted,
                    ),
                  ),
                ),
                errorText: fieldErrors['priceEgp'],
              ),
              onChanged: (_) => clearField('priceEgp'),
              validator: ProductValidation.price,
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            label('Discount Price', optional: true),
            TextFormField(
              controller: discount,
              enabled: !busy,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: deco(
                hint: 'Optional',
                prefix: const Icon(Icons.sell_outlined, size: 17),
              ),
              onChanged: (_) => clearField('priceEgp'),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return null;
                final amount = int.tryParse(text);
                if (amount == null || amount <= 0) {
                  return 'Enter a whole number';
                }
                final list = int.tryParse(price.text.trim());
                if (list != null && amount >= list) {
                  return 'Keep it below the price';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label('Description'),
          TextFormField(
            controller: description,
            enabled: !busy,
            maxLines: 3,
            maxLength: 400,
            decoration: deco(
              hint: 'Delicious vegetable burger with fresh vegetables…',
              errorText: fieldErrors['description'],
            ).copyWith(counterText: ''),
            onChanged: (_) {
              clearField('description');
              setState(() {});
            },
            validator: ProductValidation.description,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${description.text.length}/400',
              style: const TextStyle(fontSize: 11.5, color: _hintInk),
            ),
          ),
        ],
      ),
    ]);
  }

  Widget imageCard() => card('Product Image', Icons.photo_camera_outlined, [
    LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxWidth >= 330;
        return side
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: dropZone()),
                  const SizedBox(width: 12),
                  SizedBox(width: 140, height: 196, child: previewBox()),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  dropZone(),
                  const SizedBox(height: 12),
                  SizedBox(height: 170, child: previewBox()),
                ],
              );
      },
    ),
    const SizedBox(height: 14),
    label('Image URL (saved)'),
    TextFormField(
      controller: imageUrl,
      enabled: !busy,
      keyboardType: TextInputType.url,
      decoration: deco(
        hint: 'https://example.com/burger.jpg',
        prefix: const Icon(Icons.link, size: 18),
        errorText: fieldErrors['image'],
      ),
      onChanged: (_) {
        clearField('image');
        setState(() {});
      },
      validator: ProductValidation.image,
    ),
    const SizedBox(height: 7),
    const Text(
      'The catalog saves an image link. A file you choose is previewed in this browser only; it is not uploaded anywhere.',
      style: TextStyle(fontSize: 11.5, color: muted, height: 1.35),
    ),
  ]);

  Widget detailsCard(double width) {
    final side = width >= 420;
    final stock = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label('Stock Quantity', required: true),
        TextField(
          enabled: false,
          decoration: deco(
            hint: '100',
            prefix: const Icon(Icons.inventory_2_outlined, size: 17),
            disabled: true,
          ),
        ),
      ],
    );
    final unit = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label('Unit'),
        TextField(
          enabled: false,
          decoration: deco(
            hint: 'Piece',
            prefix: const Icon(Icons.straighten, size: 17),
            disabled: true,
          ),
        ),
      ],
    );
    final status = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label('Status'),
        SizedBox(
          height: 48,
          child: Align(
            alignment: Alignment.centerLeft,
            child: toggle(
              'Active',
              active,
              busy ? null : (value) => setState(() => active = value),
            ),
          ),
        ),
      ],
    );
    return card('Product Details', Icons.sell_outlined, [
      if (side)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: stock),
            const SizedBox(width: 12),
            Expanded(child: unit),
            const SizedBox(width: 12),
            Expanded(child: status),
          ],
        )
      else ...[
        stock,
        const SizedBox(height: 14),
        unit,
        const SizedBox(height: 14),
        status,
      ],
    ]);
  }

  Widget optionsCard() => card('Product Options', Icons.settings_outlined, [
    LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxWidth >= 380;
        final featured = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.star_border, size: 17, color: muted),
                SizedBox(width: 7),
                Text(
                  'Featured Product',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 4),
            toggle('Yes', true, null),
          ],
        );
        final inStock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.inventory_2_outlined, size: 17, color: muted),
                SizedBox(width: 7),
                Text(
                  'In Stock',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 4),
            toggle('Yes', true, null),
          ],
        );
        return side
            ? Row(
                children: [
                  Expanded(child: featured),
                  const SizedBox(width: 12),
                  Expanded(child: inStock),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [featured, const SizedBox(height: 10), inStock],
              );
      },
    ),
  ]);

  Widget additionalCard() => card(
    'Additional Information',
    Icons.list_alt_rounded,
    [
      label('Calories', optional: true),
      TextField(
        controller: calories,
        enabled: false,
        decoration: deco(
          hint: '250',
          prefix: const Icon(Icons.local_fire_department_outlined, size: 17),
          suffix: const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Text('kcal', style: TextStyle(fontSize: 12, color: _hintInk)),
          ),
          disabled: true,
        ),
      ),
      const SizedBox(height: 14),
      label('Preparation Time', optional: true),
      TextField(
        controller: prepTime,
        enabled: false,
        decoration: deco(
          hint: '15',
          prefix: const Icon(Icons.schedule, size: 17),
          suffix: const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Text('min', style: TextStyle(fontSize: 12, color: _hintInk)),
          ),
          disabled: true,
        ),
      ),
      const SizedBox(height: 14),
      label('Tags', optional: true),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFF7F8FA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _fieldBorder),
            ),
            child: TextButton.icon(
              onPressed: null,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Tag'),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );

  Widget footer() => Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      OutlinedButton.icon(
        onPressed: busy ? null : resetForm,
        icon: const Icon(Icons.refresh, size: 18),
        label: const Text('Reset Form'),
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: _fieldBorder),
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      const SizedBox(width: 12),
      GreenButton(
        editing ? 'Save Changes' : 'Save Product',
        Icons.save_outlined,
        busy ? () {} : submit,
      ),
    ],
  );

  Widget errorBanner() => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
    decoration: BoxDecoration(
      color: const Color(0xFFFDECEC),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFF6D2D2)),
    ),
    child: Row(
      children: [
        const Icon(Icons.error_outline, size: 18, color: Color(0xFFB3261E)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            error!,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF8C1D18)),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (context, _) {
      if (!widget.model.isAdmin) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeading(
                editing ? 'Edit Product' : 'Add New Product',
                editing
                    ? 'Update this product on your menu'
                    : 'Add a new product to your menu',
                Icons.inventory_2_outlined,
                leading: const PosMark(size: 54),
              ),
              Container(
                decoration: surface(),
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sign in as the restaurant admin to add products.',
                    ),
                    const SizedBox(height: 12),
                    GreenButton(
                      'Admin sign in',
                      Icons.lock_outline,
                      () => adminSignIn(context, widget.model),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }
      final catalog = widget.model.catalog;
      if (catalog == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final twoColumn = width >= 900;
          final inner = twoColumn ? (width - 14) * 3 / 5 : width;
          final information = informationCard(catalog, inner - 36);
          final details = detailsCard(inner - 36);
          final additional = additionalCard();
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Form(
              key: ValueKey(version),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PageHeading(
                    editing ? 'Edit Product' : 'Add New Product',
                    editing
                        ? 'Update this product on your menu'
                        : 'Add a new product to your menu',
                    Icons.inventory_2_outlined,
                    leading: const PosMark(size: 54),
                    action: width >= 620 ? backButton() : null,
                  ),
                  if (width < 620)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: backButton(),
                      ),
                    ),
                  banner(),
                  const SizedBox(height: 14),
                  if (twoColumn)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            children: [
                              information,
                              const SizedBox(height: 14),
                              details,
                              const SizedBox(height: 14),
                              optionsCard(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 2,
                          child: Column(
                            children: [
                              imageCard(),
                              const SizedBox(height: 14),
                              additional,
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        information,
                        const SizedBox(height: 14),
                        imageCard(),
                        const SizedBox(height: 14),
                        details,
                        const SizedBox(height: 14),
                        additional,
                        const SizedBox(height: 14),
                        optionsCard(),
                      ],
                    ),
                  if (error != null) errorBanner(),
                  const SizedBox(height: 18),
                  footer(),
                  const SizedBox(height: 26),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      );
    final paint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + 6;
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + 5;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorder oldDelegate) => false;
}
