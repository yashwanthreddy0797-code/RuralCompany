import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../util/format.dart';
import '../widgets/app_card.dart';
import '../widgets/app_screen.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/pro_avatar.dart';
import '../widgets/primary_button.dart';

class ServiceInProgressScreen extends StatelessWidget {
  const ServiceInProgressScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final b = store.bookingById(bookingId);
    if (b == null) {
      return AppScreen(title: context.t('progress_title'), child: const SizedBox.shrink());
    }
    final hasParts = b.price.partsApproved > 0;

    return AppScreen(
      title: context.t('progress_title'),
      bottomBar: BottomCtaBar(
        child: PrimaryButton(
          label: context.t('extra_complete_service'),
          onPressed: () {
            store.completeBooking(bookingId);
            context.pushReplacement(Routes.completed(bookingId));
          },
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.warningSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 22, height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    valueColor: AlwaysStoppedAnimation(AppColors.warning),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(context.t('progress_title'),
                      style: AppText.title.copyWith(color: AppColors.warning)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          if (b.professional != null)
            AppCard(
              child: Row(
                children: [
                  ProAvatar(professional: b.professional!, size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.professional!.name, style: AppText.title),
                        Text(context.t(b.service.nameKey), style: AppText.supporting),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(context.t('progress_start_time'), style: AppText.caption),
                      Text(_now(), style: AppText.title),
                    ],
                  ),
                ],
              ),
            ),

          const SizedBox(height: AppSpacing.lg),
          // Charges
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text(context.t('summary_service_fee'), style: AppText.body)),
                    Text(rupees(b.price.serviceFee),
                        style: AppText.bodyStrong.copyWith(color: AppColors.ink)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(context.t('service_parts_policy'), style: AppText.body),
                    ),
                    Text(
                      hasParts ? rupees(b.price.partsApproved) : context.t('progress_parts_pending'),
                      style: AppText.bodyStrong.copyWith(
                          color: hasParts ? AppColors.ink : AppColors.warning),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
          // Trust: before replacing any part
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.verified_user_rounded, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t('progress_before_replace'),
                          style: AppText.title.copyWith(color: AppColors.primaryDark)),
                      const SizedBox(height: 4),
                      Text(context.t('progress_before_replace_sub'),
                          style: AppText.supporting.copyWith(color: AppColors.primaryDark)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          if (!hasParts)
            SecondaryButton(
              label: context.t('progress_simulate_extra'),
              icon: Icons.add_circle_outline_rounded,
              onPressed: () => context.push(Routes.charge(bookingId)),
            ),
        ],
      ),
    );
  }

  String _now() {
    final n = DateTime.now();
    final h = n.hour % 12 == 0 ? 12 : n.hour % 12;
    final ampm = n.hour >= 12 ? 'PM' : 'AM';
    return '$h:${n.minute.toString().padLeft(2, '0')} $ampm';
  }
}
