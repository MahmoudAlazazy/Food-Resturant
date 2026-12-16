import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'features/pos/data/browser_storage.dart';
import 'features/pos/data/pos_http.dart';
import 'features/pos/data/remote_catalog.dart';
import 'features/pos/domain/catalog_actions.dart';
import 'features/pos/presentation/catalog_model.dart';
import 'features/pos/presentation/pos_app.dart';

void main() {
  const apiBase = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://madar-food-api.onrender.com/api',
  );
  final storage = BrowserAdminSession();
  final transport = PosHttp(http.Client(), apiBase);
  final repository = RemoteCatalog(transport, storage);
  final model = CatalogModel(CatalogActions(repository))
    ..restoreSession()
    ..load();
  runApp(
    PosApp(model: model, export: downloadCsv, fullScreen: toggleFullScreen),
  );
}
