import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../util/format.dart';
import '../widgets/app_card.dart';
import '../widgets/app_screen.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/feedback.dart';
import '../widgets/pro_avatar.dart';
import '../widgets/primary_button.dart';

class AdditionalChargeScreen extends StatelessWidget {
  const AdditionalChargeScreen({super.key, required this.bookingId});
  final String bookingId;

  static const int partPrice = 180;
  static const int laborPrice = 100;
  int get total => partPrice + laborPrice;

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final b = store.bookingById(bookingId);
    if (b == null) {
      return AppScreen(title: context.t('extra_title'), child: const SizedBox.shrink());
    }

    return AppScreen(
      title: context.t('extra_title'),
      bottomBar: BottomCtaBar(
        child: Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: context.t('extra_reject'),
                onPressed: () {
                  showToast(context, context.tr('toast_charge_rejected'),
                      icon: Icons.close_rounded);
                  context.pop();
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: PrimaryButton(
                label: '${context.t('extra_approve')} ${rupees(total)}',
                onPressed: () {
                  store.approveAdditionalCharge(bookingId, total);
                  showToast(context, context.tr('toast_charge_approved'),
                      icon: Icons.check_circle_rounded);
                  context.pop();
                },
              ),
            ),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (b.professional != null)
            Row(
              children: [
                ProAvatar(professional: b.professional!, size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${b.professional!.name} ${context.t('extra_recommends')}:',
                    style: AppText.body.copyWith(color: AppColors.ink),
                  ),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.warningSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.build_circle_rounded,
                          color: AppColors.warning),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(context.t('extra_capacitor'), style: AppText.h3),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _row(context, context.t('extra_part'), partPrice),
                const SizedBox(height: 8),
                _row(context, context.t('extra_labor'), laborPrice),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1),
                ),
                Row(
                  children: [
                    Expanded(child: Text(context.t('extra_total'), style: AppText.h3)),
                    Text(rupees(total),
                        style: AppText.h2.copyWith(color: AppColors.primaryDark)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(context.t('extra_why'), style: AppText.label),
          const SizedBox(height: 8),
          Text(context.t('extra_capacitor_why'), style: AppText.body),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, int amount) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppText.body)),
        Text(rupees(amount), style: AppText.bodyStrong.copyWith(color: AppColors.ink)),
      ],
    );
  }
}
