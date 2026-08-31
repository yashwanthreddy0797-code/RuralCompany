import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../store/app_store.dart';

extension AppContext on BuildContext {
  /// Store without subscribing to changes (for actions/callbacks).
  AppStore get store => read<AppStore>();

  /// Store with subscription (rebuilds on change).
  AppStore get watchStore => watch<AppStore>();

  /// Translate [key] in the current language. Subscribes so the widget
  /// rebuilds when the language changes.
  String t(String key) => watch<AppStore>().t(key);

  /// Translate without subscribing.
  String tr(String key) => read<AppStore>().t(key);
}
