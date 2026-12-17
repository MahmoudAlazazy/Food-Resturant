import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/local_image_picker.dart';
import '../domain/catalog.dart';
import 'catalog_model.dart';
import 'pos_style.dart';
import 'products_page.dart' show PageHeading;

const _fieldBorder = Color(0xFFE3E8EF);
const _hintInk = Color(0xFF9AA4B2);

/// The Settings page: the owner edits the shop the shopper app shows.
/// Everything here is one PATCH to /restaurant/profile.
class SettingsPage extends StatefulWidget {
  const SettingsPage(
    this.model, {
    super.key,
    required this.signOut,
  });
  final CatalogModel model;
  final VoidCallback signOut;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final address = TextEditingController();
  final fee = TextEditingController();
  final minutes = TextEditingController();

  RestaurantProfile? profile;
  String imageUrl = '';
  bool isOpen = true;
  bool loading = true;
  bool busy = false;
  bool uploading = false;
  String? error;
  Map<String, String> fieldErrors = const {};
  LocalImage? picked;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    for (final c in [name, address, fee, minutes]) {
      c.dispose();
    }
    super.dispose();
  }

  void fill(RestaurantProfile value) {
    profile = value;
    name.text = value.restaurantName;
    address.text = value.address;
    fee.text = '${value.deliveryFee}';
    minutes.text = '${value.deliveryMinutes}';
    imageUrl = value.image;
    isOpen = value.isOpen;
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final value = await widget.model.loadProfile();
      if (!mounted) return;
      setState(() {
        fill(value);
        loading = false;
      });
    } on CatalogFailure catch (e) {
      if (mounted) {
        setState(() {
          error = e.message;
          loading = false;
        });
      }
    } on Object {
      if (mounted) {
        setState(() {
          error = 'The settings could not be loaded. Try again.';
          loading = false;
        });
      }
    }
  }

  Future<void> chooseImage() async {
    try {
      final image = await pickLocalImage();
      if (image == null || !mounted) return;
      if (image.bytes.length > 5 * 1024 * 1024) {
        setState(() => error = 'That image is larger than 5MB.');
        return;
      }
      setState(() {
        picked = image;
        uploading = true;
        error = null;
      });
      try {
        final url = await widget.model.uploadImage(
          image.bytes,
          image.name,
          image.mimeType,
        );
        if (!mounted) return;
        setState(() {
          imageUrl = url;
          uploading = false;
        });
      } on CatalogFailure catch (e) {
        if (mounted) {
          setState(() {
            uploading = false;
            error = e.message;
          });
        }
      } on Object {
        if (mounted) {
          setState(() {
            uploading = false;
            error = 'The image could not be uploaded. Try again.';
          });
        }
      }
    } on Object {
      if (mounted) {
        setState(() => error = 'The file chooser could not be opened.');
      }
    }
  }

  void clearImage() => setState(() {
    picked = null;
    imageUrl = '';
  });

  void clearField(String key) {
    if (!fieldErrors.containsKey(key)) return;
    setState(() {
      fieldErrors = Map.of(fieldErrors)..remove(key);
      if (fieldErrors.isEmpty) error = null;
    });
  }

  Future<void> save() async {
    if (busy) return;
    if (!(form.currentState?.validate() ?? false)) return;
    setState(() {
      busy = true;
      error = null;
      fieldErrors = const {};
    });
    try {
      final saved = await widget.model.saveProfile(
        RestaurantProfileDraft(
          restaurantName: name.text.trim(),
          address: address.text.trim(),
          image: imageUrl.trim(),
          deliveryFee: int.parse(fee.text.trim()),
          deliveryMinutes: int.parse(minutes.text.trim()),
          isOpen: isOpen,
        ),
      );
      if (!mounted) return;
      setState(() {
        fill(saved);
        picked = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved.')),
      );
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
        setState(() => error = 'Could not save the settings. Try again.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void reset() {
    final value = profile;
    if (value == null) return;
    setState(() {
      fill(value);
      picked = null;
      error = null;
      fieldErrors = const {};
    });
  }

  InputDecoration deco({
    String? hint,
    Widget? prefix,
    Widget? suffix,
    String? errorText,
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
    suffixIconConstraints: const BoxConstraints(minWidth: 48),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _fieldBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _fieldBorder),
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

  Widget label(String text, {bool required = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Row(
      children: [
        Flexible(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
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

  Widget informationCard() => card(
    'Restaurant information',
    Icons.storefront_outlined,
    [
      label('Restaurant name', required: true),
      TextFormField(
        controller: name,
        enabled: !busy,
        maxLength: 60,
        decoration: deco(
          hint: 'Trattoria Napoli',
          errorText: fieldErrors['restaurantName'],
        ).copyWith(counterText: ''),
        onChanged: (_) => clearField('restaurantName'),
        validator: (value) {
          final text = value?.trim() ?? '';
          if (text.isEmpty) return 'Enter the restaurant name';
          if (text.length > 60) return 'Use at most 60 characters';
          return null;
        },
      ),
      const SizedBox(height: 14),
      label('Address', required: true),
      TextFormField(
        controller: address,
        enabled: !busy,
        maxLength: 120,
        decoration: deco(
          hint: '24 Corniche El Nil, Sohag',
          errorText: fieldErrors['address'],
        ).copyWith(counterText: ''),
        onChanged: (_) => clearField('address'),
        validator: (value) {
          final text = value?.trim() ?? '';
          if (text.isEmpty) return 'Enter the address';
          if (text.length > 120) return 'Use at most 120 characters';
          return null;
        },
      ),
      const SizedBox(height: 14),
      label('Cover image'),
      coverField(),
    ],
  );

  Widget coverField() {
    final provider = picked != null
        ? MemoryImage(Uint8List.fromList(picked!.bytes)) as ImageProvider
        : (imageUrl.trim().isEmpty
              ? null
              : NetworkImage(imageUrl.trim()) as ImageProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxWidth >= 360;
        final thumb = Container(
          width: 132,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F8FA),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: _fieldBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: provider == null
              ? const Center(
                  child: Text(
                    'No image',
                    style: TextStyle(fontSize: 12, color: _hintInk),
                  ),
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    Image(image: provider, fit: BoxFit.cover),
                    if (!busy && !uploading)
                      Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: InkWell(
                            onTap: clearImage,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: Color(0xCCFFFFFF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 13,
                                color: ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        );
        final drop = InkWell(
          onTap: busy || uploading ? null : chooseImage,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFFCFDFF),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: _fieldBorder),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  uploading ? Icons.hourglass_top : Icons.cloud_upload_outlined,
                  size: 19,
                  color: _hintInk,
                ),
                const SizedBox(height: 3),
                Text(
                  uploading ? 'Uploading…' : 'Choose image',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: green,
                  ),
                ),
                const Text(
                  'JPG, PNG up to 5 MB',
                  style: TextStyle(fontSize: 11, color: _hintInk),
                ),
              ],
            ),
          ),
        );
        return side
            ? Row(
                children: [
                  thumb,
                  const SizedBox(width: 12),
                  Expanded(child: drop),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [thumb, const SizedBox(height: 10), drop],
              );
      },
    );
  }

  Widget deliveryCard() {
    final pair = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              label('Delivery fee', required: true),
              TextFormField(
                controller: fee,
                enabled: !busy,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: deco(
                  hint: '200',
                  suffix: const Text(
                    'EGP',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: muted,
                    ),
                  ),
                  errorText: fieldErrors['deliveryFeeEgp'],
                ),
                onChanged: (_) => clearField('deliveryFeeEgp'),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Enter the fee';
                  final amount = int.tryParse(text);
                  if (amount == null || amount < 0) return 'Whole pounds only';
                  return null;
                },
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              label('Delivery time', required: true),
              TextFormField(
                controller: minutes,
                enabled: !busy,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: deco(
                  hint: '30',
                  suffix: const Text(
                    'min',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: muted,
                    ),
                  ),
                  errorText: fieldErrors['deliveryMinutes'],
                ),
                onChanged: (_) => clearField('deliveryMinutes'),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Enter the minutes';
                  final amount = int.tryParse(text);
                  if (amount == null || amount < 1 || amount > 240) {
                    return '1 to 240 minutes';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ],
    );
    return card('Delivery', Icons.local_shipping_outlined, [
      pair,
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _fieldBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Open for orders',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isOpen
                        ? 'Customers can place orders now'
                        : 'New orders are paused',
                    style: const TextStyle(fontSize: 11.5, color: muted),
                  ),
                ],
              ),
            ),
            Switch(
              value: isOpen,
              onChanged: busy
                  ? null
                  : (value) => setState(() => isOpen = value),
              activeThumbColor: Colors.white,
              activeTrackColor: green,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFFD7DEE7),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget accountCard() => Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
    decoration: surface(radius: 18),
    child: Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(color: mint, shape: BoxShape.circle),
          child: const Icon(Icons.person_outline, size: 15, color: green),
        ),
        const SizedBox(width: 10),
        const Text(
          'Account',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            'Signed in as ${profile?.email ?? widget.model.account?.email ?? ''}',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: muted),
          ),
        ),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: busy ? null : widget.signOut,
          icon: const Icon(Icons.logout, size: 17),
          label: const Text('Sign out'),
          style: OutlinedButton.styleFrom(
            foregroundColor: ink,
            side: const BorderSide(color: _fieldBorder),
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    ),
  );

  Widget footer() => Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      OutlinedButton.icon(
        onPressed: busy ? null : reset,
        icon: const Icon(Icons.refresh, size: 18),
        label: const Text('Reset'),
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
        busy ? 'Saving…' : 'Save changes',
        Icons.save_outlined,
        busy ? () {} : save,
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
    builder: (context, _) => LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final twoColumn = width >= 900;
        final information = informationCard();
        final delivery = deliveryCard();
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PageHeading(
                  'Settings',
                  'Your restaurant profile and delivery settings',
                  Icons.settings_outlined,
                  leading: PosMark(size: 54),
                ),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  if (twoColumn)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: information),
                        const SizedBox(width: 14),
                        Expanded(child: delivery),
                      ],
                    )
                  else ...[
                    information,
                    const SizedBox(height: 14),
                    delivery,
                  ],
                  accountCard(),
                  if (error != null) errorBanner(),
                  const SizedBox(height: 18),
                  footer(),
                  const SizedBox(height: 26),
                ],
              ],
            ),
          ),
        );
      },
    ),
  );
}
