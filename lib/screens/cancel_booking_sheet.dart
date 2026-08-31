import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/feedback.dart';
import '../widgets/primary_button.dart';

Future<void> showCancelBookingSheet(BuildContext context, String bookingId) {
  return showAppSheet<void>(context, builder: (ctx) => _CancelSheet(bookingId: bookingId));
}

class _CancelSheet extends StatelessWidget {
  const _CancelSheet({required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH, AppSpacing.md, AppSpacing.screenH, AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: SheetHandle()),
          const SizedBox(height: AppSpacing.lg),
          Container(
            width: 56, height: 56,
            decoration: const BoxDecoration(
                color: AppColors.errorSoft, shape: BoxShape.circle),
            child: const Icon(Icons.event_busy_rounded,
                color: AppColors.error, size: 28),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(context.t('cancel_title'), style: AppText.h2),
          const SizedBox(height: 6),
          Text(context.t('cancel_confirm_sub'), style: AppText.body),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.successSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(context.t('cancel_policy_free'),
                      style: AppText.supporting.copyWith(color: AppColors.success)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: context.t('cancel_keep'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: context.t('cancel_confirm'),
            onPressed: () {
              context.store.cancelBooking(bookingId);
              Navigator.of(context).pop(); // close sheet
              showToast(context, context.tr('cancel_done'),
                  icon: Icons.check_circle_rounded);
              context.go(Routes.bookings);
            },
          ),
        ],
      ),
    );
  }
}
