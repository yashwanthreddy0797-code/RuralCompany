import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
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
      child: _FramePump(
        child: MaterialApp.router(
          title: 'RuralCompany',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          routerConfig: appRouter,
          builder: (context, child) {
            // Lock text scaling to keep the mobile layout consistent.
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: mq.textScaler.clamp(maxScaleFactor: 1.2),
              ),
              child: child!,
            );
          },
        ),
      ),
    );
  }
}

/// Keeps the engine's frame loop alive with an always-running [Ticker].
///
/// On Flutter web (CanvasKit) a freshly pushed route can leave its text unpainted
/// until the next frame is scheduled by a pointer event. An idle ticker keeps
/// vsync frames flowing so newly-rasterized glyphs are drawn immediately.
class _FramePump extends StatefulWidget {
  const _FramePump({required this.child});
  final Widget child;

  @override
  State<_FramePump> createState() => _FramePumpState();
}

class _FramePumpState extends State<_FramePump>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      // No-op: an active ticker keeps requesting frames every vsync, which
      // forces pending paints (e.g. lazily-rasterized text) to be drawn.
      SchedulerBinding.instance.scheduleFrame();
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
