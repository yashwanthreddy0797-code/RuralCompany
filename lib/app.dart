import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'router/app_router.dart';
import 'store/app_store.dart';
import 'theme/app_theme.dart';

class RuralCompanyApp extends StatelessWidget {
  const RuralCompanyApp({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: store,
      child: MaterialApp.router(
        title: 'RuralCompany',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: appRouter,
        builder: (context, child) {
          // Lock text scaling to keep the mobile layout consistent in the demo.
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(
              textScaler: mq.textScaler.clamp(maxScaleFactor: 1.2),
            ),
            child: child!,
          );
        },
      ),
    );
  }
}
