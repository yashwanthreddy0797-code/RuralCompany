import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/enums.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/primary_button.dart';

class PaymentProcessingScreen extends StatefulWidget {
  const PaymentProcessingScreen({super.key, this.forceFail = false});
  final bool forceFail;

  @override
  State<PaymentProcessingScreen> createState() => _PaymentProcessingScreenState();
}

enum _State { processing, failed }

class _PaymentProcessingScreenState extends State<PaymentProcessingScreen> {
  _State _state = _State.processing;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    setState(() => _state = _State.processing);
    final store = context.store;
    final method = store.draft?.paymentMethod ?? PaymentMethodType.upi;
    final ok = await store.payments.process(
      method,
      forceFail: widget.forceFail,
    );
    if (!mounted) return;
    if (ok) {
      final booking = store.confirmBooking();
      store.clearDraft();
      context.pushReplacement(Routes.confirmed, extra: booking.id);
    } else {
      setState(() => _state = _State.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: _state == _State.processing ? _processing() : _failed(),
        ),
      ),
    );
  }

  Widget _processing() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 64,
            height: 64,
            child: CircularProgressIndicator(strokeWidth: 3.5),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(context.t('payment_processing'),
              style: AppText.h2, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(context.t('payment_processing_sub'),
              style: AppText.body, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _failed() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: const BoxDecoration(
              color: AppColors.errorSoft, shape: BoxShape.circle),
          child: const Icon(Icons.close_rounded, size: 46, color: AppColors.error),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(context.t('error_payment_title'),
            style: AppText.h2, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.xxxl),
        PrimaryButton(
          label: context.t('error_payment_retry'),
          icon: Icons.refresh_rounded,
          onPressed: _run,
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: context.t('error_payment_other'),
          onPressed: () => context.pop(),
        ),
      ],
    );
  }
}
