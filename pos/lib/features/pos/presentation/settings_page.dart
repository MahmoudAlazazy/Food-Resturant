import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/local_image_picker.dart';
import '../domain/restaurant_profile_validation.dart';
import 'catalog_model.dart';
import 'pos_style.dart';
import 'products_page.dart' show PageHeading;
import 'settings_cards.dart';
import 'settings_controller.dart';

/// The Settings page: the owner edits the shop the shopper app shows. The page
/// only draws what [SettingsController] holds; the rules live in the domain.
class SettingsPage extends StatefulWidget {
  const SettingsPage(this.model, {super.key, required this.signOut});
  final CatalogModel model;
  final VoidCallback signOut;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final form = GlobalKey<FormState>();
  late final SettingsController controller = SettingsController(
    widget.model.actions.repo,
    upload: widget.model.uploadImage,
    onSaved: (saved) async => widget.model.settingsSaved(),
  )..load();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> pickCover() async {
    try {
      final image = await pickLocalImage();
      if (image == null || !mounted) return;
      await controller.chooseImage(image);
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('The file chooser could not be opened.')),
        );
      }
    }
  }

  Future<void> save() async {
    if (!SettingsController.valid(form)) return;
    final saved = await controller.save();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(saved ? 'Settings saved.' : 'The settings were not saved.'),
      ),
    );
  }

  ImageProvider? get preview {
    final picked = controller.picked;
    if (picked != null) return MemoryImage(Uint8List.fromList(picked.bytes));
    final url = controller.imageUrl.trim();
    return url.isEmpty ? null : NetworkImage(url);
  }

  Widget informationCard() => SettingsCard(
    title: 'Restaurant information',
    icon: Icons.storefront_outlined,
    children: [
      const FieldLabel('Restaurant name', required: true),
      TextFormField(
        controller: controller.name,
        enabled: !controller.busy,
        maxLength: 60,
        decoration: settingsField(
          hint: 'Trattoria Napoli',
          errorText: controller.fieldErrors['restaurantName'],
        ).copyWith(counterText: ''),
        onChanged: (_) => controller.clearField('restaurantName'),
        validator: RestaurantProfileValidation.name,
      ),
      const SizedBox(height: 14),
      const FieldLabel('Address', required: true),
      TextFormField(
        controller: controller.address,
        enabled: !controller.busy,
        maxLength: 120,
        decoration: settingsField(
          hint: '24 Corniche El Nil, Sohag',
          errorText: controller.fieldErrors['address'],
        ).copyWith(counterText: ''),
        onChanged: (_) => controller.clearField('address'),
        validator: RestaurantProfileValidation.address,
      ),
      const SizedBox(height: 14),
      const FieldLabel('Cover image'),
      CoverImageField(
        preview: preview,
        uploading: controller.uploading,
        enabled: !controller.busy && !controller.uploading,
        onPick: pickCover,
        onClear: controller.clearImage,
      ),
    ],
  );

  Widget deliveryCard() => SettingsCard(
    title: 'Delivery',
    icon: Icons.local_shipping_outlined,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FieldLabel('Delivery fee', required: true),
                TextFormField(
                  controller: controller.fee,
                  enabled: !controller.busy,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: settingsField(
                    hint: '200',
                    suffix: const Text(
                      'EGP',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: muted,
                      ),
                    ),
                    errorText: controller.fieldErrors['deliveryFeeEgp'],
                  ),
                  onChanged: (_) => controller.clearField('deliveryFeeEgp'),
                  validator: RestaurantProfileValidation.deliveryFee,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FieldLabel('Delivery time', required: true),
                TextFormField(
                  controller: controller.minutes,
                  enabled: !controller.busy,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: settingsField(
                    hint: '30',
                    suffix: const Text(
                      'min',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: muted,
                      ),
                    ),
                    errorText: controller.fieldErrors['deliveryMinutes'],
                  ),
                  onChanged: (_) => controller.clearField('deliveryMinutes'),
                  validator: RestaurantProfileValidation.deliveryMinutes,
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      OpenForOrdersField(
        value: controller.isOpen,
        onChanged: controller.busy ? null : controller.setOpen,
      ),
    ],
  );

  Widget footer() => Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      OutlinedButton.icon(
        onPressed: controller.busy ? null : controller.reset,
        icon: const Icon(Icons.refresh, size: 18),
        label: const Text('Reset'),
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: fieldBorder),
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
        controller.busy ? 'Saving…' : 'Save changes',
        Icons.save_outlined,
        controller.busy ? () {} : save,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => LayoutBuilder(
      builder: (context, constraints) {
        final twoColumn = constraints.maxWidth >= 900;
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
                if (controller.loading)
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
                  AccountCard(
                    email: controller.email,
                    enabled: !controller.busy,
                    onSignOut: widget.signOut,
                  ),
                  if (controller.error != null)
                    SettingsErrorBanner(controller.error!),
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
