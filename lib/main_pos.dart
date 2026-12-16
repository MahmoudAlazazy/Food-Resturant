import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'features/pos/data/browser_storage.dart';
import 'features/pos/data/remote_catalog.dart';
import 'features/pos/domain/catalog_actions.dart';
import 'features/pos/presentation/catalog_model.dart';
import 'features/pos/presentation/pos_app.dart';

void main() {
  const apiBase = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://madar-food-api.onrender.com/api',
  );
  final repository = RemoteCatalog(
    http.Client(),
    BrowserAdminSession(),
    apiBase,
  );
  final model = CatalogModel(CatalogActions(repository))..load();
  runApp(
    PosApp(model: model, export: downloadCsv, fullScreen: toggleFullScreen),
  );
}
