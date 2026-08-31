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

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethodType _method = PaymentMethodType.upi;
  String _upiApp = 'Google Pay';
  bool _forceFail = false;

  static const _upiApps = ['Google Pay', 'PhonePe', 'Paytm', 'Other UPI'];

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final draft = store.draft;
    if (draft == null) {
      return AppScreen(
        title: context.t('payment_title'),
        child: EmptyState(
          icon: Icons.payment_rounded,
          title: context.t('payment_title'),
          message: context.t('search_no_results_sub'),
        ),
      );
    }
    final total = draft.price.total;
    final isCash = _method == PaymentMethodType.cash;

    return AppScreen(
      title: context.t('payment_title'),
      bottomBar: BottomCtaBar(
        child: PrimaryButton(
          label: isCash
              ? context.t('payment_confirm_booking')
              : '${context.t('payment_pay')} ${rupees(total)}',
          icon: isCash ? Icons.check_rounded : Icons.lock_rounded,
          onPressed: () {
            context.store.updateDraft((d) => d.paymentMethod = _method);
            context.push(Routes.processing, extra: _forceFail && !isCash);
          },
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Total
          AppCard(
            color: AppColors.primary,
            borderColor: AppColors.primary,
            child: Row(
              children: [
                Expanded(
                  child: Text(context.t('summary_total'),
                      style: AppText.body.copyWith(color: Colors.white70)),
                ),
                Text(rupees(total),
                    style: AppText.h1.copyWith(color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          _method_(context, PaymentMethodType.upi, Icons.account_balance_wallet_rounded,
              context.t('payment_upi'), null),
          if (_method == PaymentMethodType.upi) _upiOptions(context),
          _method_(context, PaymentMethodType.card, Icons.credit_card_rounded,
              context.t('payment_card'), context.t('payment_add_card')),
          _method_(context, PaymentMethodType.cash, Icons.payments_rounded,
              context.t('payment_cash'), context.t('payment_cash_sub')),
          _walletDisabled(context),

          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              const Icon(Icons.lock_rounded, size: 15, color: AppColors.success),
              const SizedBox(width: 6),
              Expanded(child: Text(context.t('payment_secure'), style: AppText.caption)),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),
          // Demo-only: simulate failure
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceSunken,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                DemoBadge(label: context.t('demo_badge')),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(context.t('error_payment_title'),
                      style: AppText.supporting),
                ),
                Switch(
                  value: _forceFail,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) => setState(() => _forceFail = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _method_(BuildContext context, PaymentMethodType type, IconData icon,
      String title, String? sub) {
    final selected = _method == type;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: () => setState(() => _method = type),
        borderColor: selected ? AppColors.primary : AppColors.border,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.title),
                  if (sub != null) ...[
                    const SizedBox(height: 2),
                    Text(sub, style: AppText.supporting),
                  ],
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.primary : AppColors.borderStrong,
            ),
          ],
        ),
      ),
    );
  }

  Widget _upiOptions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 8, right: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final app in _upiApps)
            GestureDetector(
              onTap: () => setState(() => _upiApp = app),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: _upiApp == app ? AppColors.primarySoft : AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: _upiApp == app ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(
                  app == 'Other UPI' ? context.t('payment_other_upi') : app,
                  style: AppText.supporting.copyWith(
                    color: _upiApp == app ? AppColors.primaryDark : AppColors.inkSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _walletDisabled(BuildContext context) {
    return Opacity(
      opacity: 0.6,
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.surfaceSunken,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(Icons.account_balance_wallet_outlined,
                  color: AppColors.inkTertiary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.t('payment_wallet'), style: AppText.title),
                  const SizedBox(height: 2),
                  Text(context.t('payment_wallet_sub'), style: AppText.supporting),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
