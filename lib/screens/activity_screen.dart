import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../models/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_card.dart';
import '../widgets/states.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final items = store.notifications;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: AppSpacing.screenH,
        title: Text(context.t('activity_title'), style: AppText.h2),
        actions: [
          if (store.unreadNotifications > 0)
            TextButton(
              onPressed: store.markAllNotificationsRead,
              child: Text(context.t('activity_mark_read'),
                  style: AppText.supporting.copyWith(
                      color: AppColors.primary, fontWeight: FontWeight.w700)),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: items.isEmpty
          ? EmptyState(
              icon: Icons.notifications_none_rounded,
              title: context.t('activity_empty_title'),
              message: context.t('activity_empty_sub'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.screenH),
              physics: const BouncingScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _NotificationTile(item: items[i]),
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});
  final AppNotification item;

  @override
  Widget build(BuildContext context) {
    final (icon, color, bg) = _visual(item.type);
    return AppCard(
      padding: const EdgeInsets.all(14),
      color: item.read ? AppColors.surface : AppColors.primarySofter,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(context.t(item.titleKey),
                          style: AppText.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    if (!item.read)
                      const CircleAvatar(radius: 4, backgroundColor: AppColors.primary),
                  ],
                ),
                const SizedBox(height: 3),
                Text(context.t(item.bodyKey), style: AppText.supporting),
                const SizedBox(height: 6),
                Text(context.t(item.timeAgoKey), style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }

  (IconData, Color, Color) _visual(AppNotificationType type) {
    return switch (type) {
      AppNotificationType.technician =>
        (Icons.directions_car_rounded, AppColors.warning, AppColors.warningSoft),
      AppNotificationType.booking =>
        (Icons.check_circle_rounded, AppColors.success, AppColors.successSoft),
      AppNotificationType.payment =>
        (Icons.payments_rounded, AppColors.primary, AppColors.primarySoft),
      AppNotificationType.warranty =>
        (Icons.shield_rounded, AppColors.info, AppColors.infoSoft),
      AppNotificationType.promo =>
        (Icons.local_offer_rounded, AppColors.primary, AppColors.primarySoft),
      AppNotificationType.reminder =>
        (Icons.event_repeat_rounded, AppColors.info, AppColors.infoSoft),
    };
  }
}
