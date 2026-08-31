import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';

/// Hosts the four primary tabs with a preserved-state indexed stack.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final unread = context.watchStore.unreadNotifications;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                _item(context, 0, Icons.home_rounded, Icons.home_outlined, 'nav_home'),
                _item(context, 1, Icons.event_note_rounded, Icons.event_note_outlined, 'nav_bookings'),
                _item(context, 2, Icons.notifications_rounded, Icons.notifications_none_rounded, 'nav_activity', badge: unread),
                _item(context, 3, Icons.person_rounded, Icons.person_outline_rounded, 'nav_account'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int index, IconData active, IconData inactive,
      String labelKey, {int badge = 0}) {
    final selected = navigationShell.currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => navigationShell.goBranch(index,
            initialLocation: index == navigationShell.currentIndex),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(selected ? active : inactive,
                    color: selected ? AppColors.primary : AppColors.inkQuaternary,
                    size: 25),
                if (badge > 0)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      decoration: const BoxDecoration(
                          color: AppColors.error, shape: BoxShape.circle),
                      child: Text('$badge',
                          textAlign: TextAlign.center,
                          style: AppText.caption.copyWith(
                              color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(context.t(labelKey),
                style: AppText.caption.copyWith(
                  color: selected ? AppColors.primary : AppColors.inkQuaternary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 11,
                )),
          ],
        ),
      ),
    );
  }
}
