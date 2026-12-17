import 'package:flutter/widgets.dart';

import '../data/local_image_picker.dart';
import '../domain/catalog.dart';
import '../domain/restaurant_profile_validation.dart';

/// Everything the Settings screen does, away from the widgets: it loads the
/// shop, holds what the owner typed, uploads the cover and saves the form.
class SettingsController extends ChangeNotifier {
  SettingsController(
    this._gateway, {
    required this.upload,
    required this.onSaved,
  });
  final RestaurantProfileGateway _gateway;

  /// Uploads the picked cover and answers with the URL to store.
  final Future<String> Function(
    List<int> bytes,
    String name,
    String mimeType,
  )
  upload;
  final Future<void> Function(RestaurantProfile saved) onSaved;

  final name = TextEditingController();
  final address = TextEditingController();
  final fee = TextEditingController();
  final minutes = TextEditingController();

  RestaurantProfile? profile;
  LocalImage? picked;

  /// The cover the owner picked here, or empty when the shop has none of its
  /// own. A stock photo that shipped with the demo data is not shown as if it
  /// were this restaurant's.
  String imageUrl = '';
  String _storedImage = '';
  bool isOpen = true;
  bool loading = true;
  bool busy = false;
  bool uploading = false;
  String? error;
  Map<String, String> fieldErrors = const {};

  /// The email the owner signed in with, for the account line.
  String get email => profile?.email ?? '';

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      fill(await _gateway.loadProfile());
    } on CatalogFailure catch (e) {
      error = e.message;
    } on Object {
      error = 'The settings could not be loaded. Try again.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void fill(RestaurantProfile value) {
    profile = value;
    name.text = value.restaurantName;
    address.text = value.address;
    fee.text = '${value.deliveryFee}';
    minutes.text = '${value.deliveryMinutes}';
    _storedImage = value.image;
    imageUrl = value.image.contains('/uploads/') ? value.image : '';
    isOpen = value.isOpen;
    picked = null;
  }

  void reset() {
    final value = profile;
    if (value == null) return;
    fill(value);
    error = null;
    fieldErrors = const {};
    notifyListeners();
  }

  void setOpen(bool value) {
    isOpen = value;
    notifyListeners();
  }

  /// Drops a server-side complaint about one field as soon as it is edited.
  void clearField(String key) {
    if (!fieldErrors.containsKey(key)) return;
    fieldErrors = Map.of(fieldErrors)..remove(key);
    if (fieldErrors.isEmpty) error = null;
    notifyListeners();
  }

  void clearImage() {
    picked = null;
    imageUrl = '';
    notifyListeners();
  }

  Future<void> chooseImage(LocalImage image) async {
    if (image.bytes.length > 5 * 1024 * 1024) {
      error = 'That image is larger than 5MB.';
      notifyListeners();
      return;
    }
    picked = image;
    uploading = true;
    error = null;
    notifyListeners();
    try {
      imageUrl = await upload(image.bytes, image.name, image.mimeType);
    } on CatalogFailure catch (e) {
      error = e.message;
    } on Object {
      error = 'The image could not be uploaded. Try again.';
    } finally {
      uploading = false;
      notifyListeners();
    }
  }

  /// Saves the form. The caller validates the fields first; this only talks to
  /// the API and turns its answer into state.
  Future<bool> save() async {
    if (busy) return false;
    busy = true;
    error = null;
    fieldErrors = const {};
    notifyListeners();
    try {
      final saved = await _gateway.saveProfile(
        RestaurantProfileDraft(
          restaurantName: name.text.trim(),
          address: address.text.trim(),
          // Keep the cover the shop already had unless this screen replaced it.
          image: imageUrl.trim().isEmpty ? _storedImage : imageUrl.trim(),
          deliveryFee: int.parse(fee.text.trim()),
          deliveryMinutes: int.parse(minutes.text.trim()),
          isOpen: isOpen,
        ),
      );
      fill(saved);
      await onSaved(saved);
      return true;
    } on CatalogFailure catch (e) {
      fieldErrors = e.fields;
      error = e.fields.isEmpty
          ? e.message
          : 'Check the fields marked below.';
      return false;
    } on Object {
      error = 'Could not save the settings. Try again.';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// True when the form would pass the same rules the API applies.
  static bool valid(GlobalKey<FormState> form) =>
      form.currentState?.validate() ?? false;

  static String? validateName(String? value) =>
      RestaurantProfileValidation.name(value);
  static String? validateAddress(String? value) =>
      RestaurantProfileValidation.address(value);
  static String? validateFee(String? value) =>
      RestaurantProfileValidation.deliveryFee(value);
  static String? validateMinutes(String? value) =>
      RestaurantProfileValidation.deliveryMinutes(value);

  @override
  void dispose() {
    for (final controller in [name, address, fee, minutes]) {
      controller.dispose();
    }
    super.dispose();
  }
}
