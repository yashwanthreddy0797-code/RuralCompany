import 'package:flutter/material.dart';

import 'app.dart';
import 'store/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore();
  await store.init();
  runApp(RuralCompanyApp(store: store));
}
