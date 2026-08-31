import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/enums.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../util/format.dart';
import '../widgets/app_card.dart';
import '../widgets/app_screen.dart';
import '../widgets/badges.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/primary_button.dart';
import '../widgets/states.dart';

class ServiceDetailScreen extends StatelessWidget {
  const ServiceDetailScreen({super.key, required this.serviceId});
  final String serviceId;

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final s = store.services.byId(serviceId);
    if (s == null) {
      return AppScreen(
        title: context.t('services_title'),
        child: EmptyState(
          icon: Icons.search_off_rounded,
          title: context.t('search_no_results'),
          message: context.t('search_no_results_sub'),
        ),
      );
    }
    final saved = store.isServiceSaved(s.id);
    final priceIsInspection = s.pricingType == PricingType.inspection;

    return AppScreen(
      title: context.t(s.nameKey),
      actions: [
        IconButton(
          onPressed: () => store.toggleSavedService(s.id),
          icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: saved ? AppColors.primary : AppColors.ink),
        ),
      ],
      bottomBar: BottomCtaBar(
        leading: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
                priceIsInspection
                    ? context.t('inspection_required')
                    : context.t('service_starting_price'),
                style: AppText.caption),
            Text(rupees(s.basePrice),
                style: AppText.h2.copyWith(color: AppColors.primaryDark)),
          ],
        ),
        child: PrimaryButton(
          label: context.t('service_book'),
          onPressed: () {
            store.startBooking(s);
            context.push(Routes.problem);
          },
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(s.icon, color: AppColors.primary, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t(s.nameKey), style: AppText.h2),
                    const SizedBox(height: 4),
                    Text(context.t(s.descriptionKey), style: AppText.body),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // Price + duration
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: _stat(context, context.t('service_starting_price'),
                      rupees(s.basePrice)),
                ),
                Container(width: 1, height: 40, color: AppColors.divider),
                Expanded(
                  child: _stat(context, context.t('service_duration'),
                      context.t(s.durationKey)),
                ),
              ],
            ),
          ),
          if (!priceIsInspection) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    size: 15, color: AppColors.inkTertiary),
                const SizedBox(width: 6),
                Text(context.t('service_parts_note'), style: AppText.caption),
              ],
            ),
          ],

          const SizedBox(height: AppSpacing.xl),
          Text(context.t('service_whats_included'), style: AppText.h3),
          const SizedBox(height: 12),
          _included(context, context.t('trust_verified_pros')),
          _included(context, context.t('service_describe_problem')),
          _included(context, context.t('warranty_days')),
          _included(context, context.t('trust_transparent_pricing')),

          const SizedBox(height: AppSpacing.xl),
          // Trust indicators
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              TrustPill(icon: Icons.verified_user_rounded, label: context.t('trust_verified_pros')),
              TrustPill(icon: Icons.price_check_rounded, label: context.t('trust_transparent_pricing')),
              TrustPill(icon: Icons.support_agent_rounded, label: context.t('trust_service_support')),
              TrustPill(icon: Icons.shield_rounded, label: context.t('trust_warranty_available')),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),
          SecondaryButton(
            label: context.t('service_describe_different'),
            icon: Icons.edit_note_rounded,
            onPressed: () {
              store.startBooking(s);
              context.push(Routes.notSure);
            },
          ),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.caption),
        const SizedBox(height: 4),
        Text(value, style: AppText.h3.copyWith(color: AppColors.ink)),
      ],
    );
  }

  Widget _included(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.successSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.check_rounded, size: 18, color: AppColors.success),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: AppText.body.copyWith(color: AppColors.ink))),
        ],
      ),
    );
  }
}
