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
import '../widgets/states.dart';
import 'bookings_screen.dart' show formatShortDate;

class BookingSummaryScreen extends StatelessWidget {
  const BookingSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final draft = store.draft;
    if (draft == null) {
      return AppScreen(
        title: context.t('summary_title'),
        child: EmptyState(
          icon: Icons.receipt_long_rounded,
          title: context.t('summary_title'),
          message: context.t('search_no_results_sub'),
        ),
      );
    }

    final price = draft.price;
    final problems = draft.problemKeys.map((k) => context.t(k)).join(', ');
    final when = draft.isAsap
        ? context.t('asap')
        : '${draft.date != null ? formatShortDate(draft.date!) : context.t('today')}${draft.timeSlot.isNotEmpty ? ', ${draft.timeSlot}' : ''}';

    return AppScreen(
      title: context.t('summary_title'),
      bottomBar: BottomCtaBar(
        leading: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.t('summary_total'), style: AppText.caption),
            Text(rupees(price.total),
                style: AppText.h2.copyWith(color: AppColors.primaryDark)),
          ],
        ),
        child: PrimaryButton(
          label: context.t('summary_continue_payment'),
          onPressed: () => context.push(Routes.payment),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Service
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSunken,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(draft.service.icon, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t('summary_service'), style: AppText.caption),
                      Text(context.t(draft.service.nameKey), style: AppText.title),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (problems.isNotEmpty || draft.problemText.isNotEmpty)
            _infoCard(context, context.t('summary_problem'),
                [problems, draft.problemText].where((e) => e.isNotEmpty).join(' · ')),

          if (draft.professional != null) ...[
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                children: [
                  ProAvatar(professional: draft.professional!, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.t('summary_professional'), style: AppText.caption),
                        Row(
                          children: [
                            Text(draft.professional!.name, style: AppText.title),
                            const SizedBox(width: 4),
                            const Icon(Icons.verified_rounded,
                                size: 15, color: AppColors.verified),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),
          _infoCard(context, context.t('summary_location'),
              draft.address?.fullLine ??
                  '${draft.place?.name ?? store.place.name}, ${draft.place?.region ?? store.place.region}'),

          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _infoCard(context, context.t('summary_date'),
                  draft.isAsap ? context.t('asap') : (draft.date != null ? formatShortDate(draft.date!) : context.t('today')))),
              const SizedBox(width: 12),
              Expanded(child: _infoCard(context, context.t('summary_time'),
                  draft.isAsap ? context.t('datetime_asap_sub') : (draft.timeSlot.isEmpty ? when : draft.timeSlot))),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),
          // Pricing
          AppCard(
            child: Column(
              children: [
                _priceRow(context, context.t('summary_service_fee'), price.serviceFee),
                _priceRow(context, context.t('summary_platform_fee'), price.platformFee),
                _priceRow(context, context.t('summary_travel_fee'), price.travelFee),
                _priceRow(context, context.t('summary_taxes'), price.taxes),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1),
                ),
                Row(
                  children: [
                    Expanded(child: Text(context.t('summary_total'), style: AppText.h3)),
                    Text(rupees(price.total),
                        style: AppText.h2.copyWith(color: AppColors.primaryDark)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _note(context, Icons.info_outline_rounded, context.t('summary_parts_note')),

          const SizedBox(height: AppSpacing.xl),
          _pillNote(context, Icons.shield_rounded, context.t('summary_protection'),
              context.t('summary_protection_sub'), AppColors.success, AppColors.successSoft),
          const SizedBox(height: 10),
          _pillNote(context, Icons.event_busy_rounded, context.t('summary_cancellation'),
              null, AppColors.info, AppColors.infoSoft),
        ],
      ),
    );
  }

  Widget _infoCard(BuildContext context, String label, String value) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.caption),
          const SizedBox(height: 4),
          Text(value, style: AppText.bodyStrong.copyWith(color: AppColors.ink)),
        ],
      ),
    );
  }

  Widget _priceRow(BuildContext context, String label, int amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppText.body)),
          Text(rupees(amount),
              style: AppText.bodyStrong.copyWith(color: AppColors.ink)),
        ],
      ),
    );
  }

  Widget _note(BuildContext context, IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: AppColors.inkTertiary),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: AppText.caption)),
      ],
    );
  }

  Widget _pillNote(BuildContext context, IconData icon, String title, String? sub,
      Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.title.copyWith(color: fg)),
                if (sub != null) ...[
                  const SizedBox(height: 2),
                  Text(sub, style: AppText.supporting.copyWith(color: fg)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
