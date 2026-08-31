import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Consistent chrome for pushed screens: a title, back button, optional actions
/// and an optional sticky bottom bar.
class AppScreen extends StatelessWidget {
  const AppScreen({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.actions,
    this.bottomBar,
    this.scrollable = true,
    this.padding = const EdgeInsets.fromLTRB(
        AppSpacing.screenH, AppSpacing.lg, AppSpacing.screenH, AppSpacing.xxxl),
    this.showBack = true,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget>? actions;
  final Widget? bottomBar;
  final bool scrollable;
  final EdgeInsets padding;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final body = scrollable
        ? SingleChildScrollView(
            padding: padding,
            physics: const BouncingScrollPhysics(),
            child: child,
          )
        : Padding(padding: padding, child: child);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: showBack ? 0 : AppSpacing.screenH,
        leading: showBack
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
                tooltip: 'Back',
              )
            : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: AppText.h3, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (subtitle != null)
              Text(subtitle!,
                  style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
        actions: actions,
      ),
      body: body,
      bottomNavigationBar: bottomBar,
    );
  }
}

/// Section label used inside forms and detail screens.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Text(text, style: AppText.label.copyWith(color: AppColors.inkSecondary)),
      );
}
