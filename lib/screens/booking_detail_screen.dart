import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/booking.dart';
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
import '../widgets/booking_timeline.dart';
import '../widgets/feedback.dart';
import '../widgets/pro_avatar.dart';
import '../widgets/primary_button.dart';
import 'bookings_screen.dart' show formatShortDate;
import 'cancel_booking_sheet.dart';

class BookingDetailScreen extends StatelessWidget {
  const BookingDetailScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final b = store.bookingById(bookingId);
    if (b == null) {
      return AppScreen(title: context.t('detail_title'), child: const SizedBox.shrink());
    }

    final isActive = b.status == BookingStatus.confirmed ||
        b.status == BookingStatus.onTheWay ||
        b.status == BookingStatus.inProgress;
    final when = b.isAsap
        ? context.t('asap')
        : '${b.date != null ? formatShortDate(b.date!) : context.t('today')}${b.timeSlot.isNotEmpty ? ', ${b.timeSlot}' : ''}';

    return AppScreen(
      title: context.t('detail_title'),
      subtitle: b.id,
      bottomBar: BottomBarForBooking(booking: b, isActive: isActive),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status
          Row(
            children: [
              StatusBadge(status: b.status, label: context.t(b.status.labelKey)),
              const Spacer(),
              Text(when, style: AppText.supporting),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Service + pro
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 46, height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSunken,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(b.service.icon, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.t(b.service.nameKey), style: AppText.title),
                          Text(context.t(b.service.descriptionKey),
                              style: AppText.supporting,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ],
                ),
                if (b.professional != null) ...[
                  const Divider(height: 22),
                  Row(
                    children: [
                      ProAvatar(professional: b.professional!, size: 36),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(b.professional!.name, style: AppText.title),
                      ),
                      const Icon(Icons.verified_rounded,
                          size: 16, color: AppColors.verified),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),
          if (b.address != null)
            _infoCard(context, Icons.location_on_outlined,
                context.t('summary_location'), b.address!.fullLine),

          const SizedBox(height: AppSpacing.xl),
          // Timeline
          if (b.status != BookingStatus.cancelled) ...[
            Text(context.t('detail_status'), style: AppText.h3),
            const SizedBox(height: 12),
            AppCard(
              child: BookingTimeline(
                steps: _steps(context),
                current: b.status == BookingStatus.completed
                    ? TrackStage.completed
                    : b.trackStage,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],

          // Pricing
          Text(context.t('summary_pricing'), style: AppText.h3),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                _priceRow(context, context.t('summary_service_fee'), b.price.serviceFee),
                if (b.price.partsApproved > 0)
                  _priceRow(context, context.t('service_parts_policy'), b.price.partsApproved),
                _priceRow(context, context.t('summary_platform_fee'), b.price.platformFee),
                _priceRow(context, context.t('summary_travel_fee'), b.price.travelFee),
                _priceRow(context, context.t('summary_taxes'), b.price.taxes),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1),
                ),
                Row(
                  children: [
                    Expanded(child: Text(context.t('summary_total'), style: AppText.h3)),
                    Text(rupees(b.price.total),
                        style: AppText.h2.copyWith(color: AppColors.primaryDark)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _infoCard(context, Icons.payments_rounded,
                    context.t('detail_payment_method'), _payLabel(context, b.paymentMethod)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _infoCard(context, Icons.shield_rounded,
                    context.t('detail_warranty'), context.t('completed_warranty')),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),
          // Secondary actions
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _chipAction(context, Icons.download_rounded,
                  context.t('detail_download_invoice'),
                  () => showToast(context, context.tr('detail_download_invoice'),
                      icon: Icons.download_rounded)),
              _chipAction(context, Icons.report_gmailerrorred_rounded,
                  context.t('detail_report_issue'),
                  () => context.push(Routes.reportIssue, extra: b.id)),
              _chipAction(context, Icons.support_agent_rounded,
                  context.t('detail_contact_support'),
                  () => context.push(Routes.help)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoCard(BuildContext context, IconData icon, String label, String value) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.inkTertiary),
              const SizedBox(width: 6),
              Text(label, style: AppText.caption),
            ],
          ),
          const SizedBox(height: 6),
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
          Text(rupees(amount), style: AppText.bodyStrong.copyWith(color: AppColors.ink)),
        ],
      ),
    );
  }

  Widget _chipAction(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(label, style: AppText.supporting.copyWith(
                color: AppColors.inkSecondary, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  String _payLabel(BuildContext context, PaymentMethodType? m) => switch (m) {
        PaymentMethodType.upi => context.t('payment_upi'),
        PaymentMethodType.card => context.t('payment_card'),
        PaymentMethodType.cash => context.t('payment_cash'),
        PaymentMethodType.wallet => context.t('payment_wallet'),
        null => '—',
      };

  List<TimelineStep> _steps(BuildContext context) => [
        TimelineStep(TrackStage.confirmed, context.t('track_status_confirmed')),
        TimelineStep(TrackStage.assigned, context.t('track_status_assigned')),
        TimelineStep(TrackStage.onWay, context.t('track_status_on_way')),
        TimelineStep(TrackStage.started, context.t('track_status_started')),
        TimelineStep(TrackStage.completed, context.t('track_status_completed')),
      ];
}

class BottomBarForBooking extends StatelessWidget {
  const BottomBarForBooking({super.key, required this.booking, required this.isActive});
  final Booking booking;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    if (booking.status == BookingStatus.completed) {
      return _bar(
        child: PrimaryButton(
          label: context.t('detail_book_again'),
          icon: Icons.refresh_rounded,
          onPressed: () => _rebook(context),
        ),
      );
    }
    if (booking.status == BookingStatus.cancelled) {
      return _bar(
        child: PrimaryButton(
          label: context.t('detail_book_again'),
          icon: Icons.refresh_rounded,
          onPressed: () => _rebook(context),
        ),
      );
    }
    // Active
    return _bar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PrimaryButton(
            label: context.t('detail_track'),
            icon: Icons.location_searching_rounded,
            onPressed: () => context.push(Routes.track(booking.id)),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: context.t('detail_reschedule'),
                  onPressed: () => context.push(Routes.reschedule(booking.id)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => showCancelBookingSheet(context, booking.id),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.errorSoft),
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(context.t('detail_cancel_booking'),
                      style: AppText.button.copyWith(color: AppColors.error)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _rebook(BuildContext context) {
    context.store.rebookFrom(booking);
    context.push(Routes.dateTime);
  }

  Widget _bar({required Widget child}) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH, AppSpacing.md, AppSpacing.screenH, AppSpacing.md),
          child: child,
        ),
      ),
    );
  }
}
