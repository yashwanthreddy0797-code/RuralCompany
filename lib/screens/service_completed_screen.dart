import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../util/format.dart';
import '../widgets/app_card.dart';
import '../widgets/feedback.dart';
import '../widgets/primary_button.dart';

class ServiceCompletedScreen extends StatelessWidget {
  const ServiceCompletedScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final b = store.bookingById(bookingId);
    if (b == null) {
      return Scaffold(body: Center(child: Text(context.t('search_no_results'))));
    }
    final p = b.price;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screenH),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    Center(
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: const BoxDecoration(
                            color: AppColors.successSoft, shape: BoxShape.circle),
                        child: const Icon(Icons.check_circle_rounded,
                            size: 54, color: AppColors.success),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(context.t('completed_title'),
                        style: AppText.h1, textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Text(context.t(b.service.nameKey),
                        style: AppText.body, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.xxl),

                    // Invoice
                    AppCard(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Text(context.t('completed_invoice'), style: AppText.h3),
                              const Spacer(),
                              Text(b.id, style: AppText.caption),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _row(context, context.t('summary_service_fee'), p.serviceFee),
                          if (p.partsApproved > 0)
                            _row(context, context.t('service_parts_policy'), p.partsApproved),
                          _row(context, context.t('summary_platform_fee'), p.platformFee),
                          _row(context, context.t('summary_travel_fee'), p.travelFee),
                          _row(context, context.t('summary_taxes'), p.taxes),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(height: 1),
                          ),
                          Row(
                            children: [
                              Expanded(child: Text(context.t('completed_total'), style: AppText.h3)),
                              Text(rupees(p.total),
                                  style: AppText.h2.copyWith(color: AppColors.primaryDark)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.successSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.shield_rounded, color: AppColors.success),
                          const SizedBox(width: 10),
                          Text(context.t('completed_warranty'),
                              style: AppText.title.copyWith(color: AppColors.success)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenH),
              child: Column(
                children: [
                  PrimaryButton(
                    label: context.t('completed_rate'),
                    icon: Icons.star_rounded,
                    onPressed: () => context.pushReplacement(Routes.rating(bookingId)),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: context.t('completed_view_invoice'),
                          onPressed: () => showToast(
                              context, context.tr('detail_download_invoice'),
                              icon: Icons.download_rounded),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SecondaryButton(
                          label: context.t('completed_book_another'),
                          onPressed: () => context.go(Routes.home),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, int amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppText.body)),
          Text(rupees(amount), style: AppText.bodyStrong.copyWith(color: AppColors.ink)),
        ],
      ),
    );
  }
}
