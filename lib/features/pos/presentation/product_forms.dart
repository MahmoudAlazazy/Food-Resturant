import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../domain/catalog.dart';
import '../domain/catalog_actions.dart';
import 'catalog_model.dart';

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

class ProductForm extends StatefulWidget {
  const ProductForm(this.model, {super.key, this.product, required this.done});
  final CatalogModel model;
  final Product? product;
  final VoidCallback done;
  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.product?.name);
  late final id = TextEditingController(text: widget.product?.id);
  late final price = TextEditingController(
    text: widget.product?.price.toString(),
  );
  late final description = TextEditingController(
    text: widget.product?.description,
  );
  late final image = TextEditingController(text: widget.product?.image);
  late bool active = widget.product?.active ?? true;
  late String? category = widget.product?.categoryId;
  late String? restaurant = widget.product?.restaurantId;
  bool busy = false;
  String? error;

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.model.save(
        ProductDraft(
          id: id.text.trim(),
          name: name.text.trim(),
          categoryId: category!,
          restaurantId: restaurant!,
          price: int.parse(price.text),
          description: description.text.trim(),
          image: image.text.trim(),
          active: active,
        ),
        editing: widget.product != null,
      );
      if (mounted) widget.done();
    } on CatalogFailure catch (e) {
      if (mounted) setState(() => error = e.message);
    } on Object {
      if (mounted)
        setState(() => error = 'Could not save the product. Try again.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    for (final c in [name, id, price, description, image]) {
      c.dispose();
    }
    super.dispose();
  }

  InputDecoration field(String title, [String? helper]) => InputDecoration(
    labelText: title,
    helperText: helper,
    helperMaxLines: 2,
    border: const OutlineInputBorder(),
  );
  Widget select(
    String label,
    String? current,
    List<CatalogOption> choices,
    ValueChanged<String?> changed,
  ) => DropdownButtonFormField<String>(
    initialValue: choices.any((c) => c.id == current) ? current : null,
    items: [
      for (final choice in choices)
        DropdownMenuItem(value: choice.id, child: Text(choice.name)),
    ],
    onChanged: busy ? null : changed,
    decoration: field(label),
    validator: (value) => value == null ? 'Select $label' : null,
  );

  @override
  Widget build(BuildContext context) {
    final catalog = widget.model.catalog;
    if (catalog == null)
      return const Center(
        child: Text('The catalog must load before you can edit products.'),
      );
    return Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: name,
            enabled: !busy,
            maxLength: 80,
            decoration: field('Product name'),
            onChanged: (value) {
              if (widget.product == null &&
                  (id.text.isEmpty || id.text == _lastSlug))
                id.text = CatalogActions.slug(value);
              _lastSlug = CatalogActions.slug(value);
            },
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter a product name'
                : null,
          ),
          if (widget.product == null) ...[
            TextFormField(
              controller: id,
              enabled: !busy,
              decoration: field(
                'Product ID',
                'Lowercase letters, numbers and hyphens only.',
              ),
              validator: (value) =>
                  RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$')
                      .hasMatch(value?.trim() ?? '')
                  ? null
                  : 'Enter a valid product ID',
            ),
            const SizedBox(height: 14),
          ],
          select(
            'Category',
            category,
            catalog.categories,
            (value) => category = value,
          ),
          const SizedBox(height: 14),
          select(
            'Restaurant',
            restaurant,
            catalog.restaurants,
            (value) => restaurant = value,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: price,
            enabled: !busy,
            decoration: field('Price (EGP)'),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) => (int.tryParse(value ?? '') ?? 0) <= 0
                ? 'Enter a positive price'
                : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: image,
            enabled: !busy,
            decoration: field(
              'Image URL',
              'Use an HTTPS link. Direct file upload is not available on this server.',
            ),
            keyboardType: TextInputType.url,
            validator: (value) {
              if (value == null || value.trim().isEmpty) return null;
              final uri = Uri.tryParse(value.trim());
              return uri?.scheme == 'https' && (uri?.host.isNotEmpty ?? false)
                  ? null
                  : 'Enter a valid HTTPS URL';
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: description,
            enabled: !busy,
            decoration: field('Description'),
            maxLines: 2,
            maxLength: 400,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Active'),
            subtitle: const Text('Show this product to customers.'),
            value: active,
            onChanged: busy ? null : (value) => setState(() => active = value),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                error!,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: busy ? null : submit,
              icon: const Icon(Icons.check),
              label: Text(busy ? 'Saving…' : 'Save product'),
            ),
          ),
        ],
      ),
    );
  }

  String _lastSlug = '';
}
