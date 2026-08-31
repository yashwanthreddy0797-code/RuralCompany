import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_card.dart';
import '../widgets/feedback.dart';
import '../widgets/pro_avatar.dart';
import '../widgets/primary_button.dart';
import 'bookings_screen.dart' show formatShortDate;

class BookingConfirmedScreen extends StatefulWidget {
  const BookingConfirmedScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  State<BookingConfirmedScreen> createState() => _BookingConfirmedScreenState();
}

class _BookingConfirmedScreenState extends State<BookingConfirmedScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700))
        ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.watchStore.bookingById(widget.bookingId);
    if (booking == null) {
      return Scaffold(body: Center(child: Text(context.t('search_no_results'))));
    }
    final arrival = booking.isAsap
        ? context.t('datetime_asap_sub')
        : '${booking.date != null ? formatShortDate(booking.date!) : context.t('today')}${booking.timeSlot.isNotEmpty ? ', ${booking.timeSlot}' : ''}';

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screenH),
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.xxl),
                    ScaleTransition(
                      scale: CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: const BoxDecoration(
                            color: AppColors.successSoft, shape: BoxShape.circle),
                        child: const Icon(Icons.check_circle_rounded,
                            size: 60, color: AppColors.success),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(context.t('confirmed_title'),
                        style: AppText.h1, textAlign: TextAlign.center),
                    const SizedBox(height: 6),
                    Text(context.t('confirmed_sub'),
                        style: AppText.body, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.xxl),
                    AppCard(
                      child: Column(
                        children: [
                          _row(context, context.t('summary_service'),
                              context.t(booking.service.nameKey), booking.service.icon),
                          if (booking.professional != null) ...[
                            const Divider(height: 22),
                            Row(
                              children: [
                                ProAvatar(professional: booking.professional!, size: 36),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(context.t('summary_professional'),
                                          style: AppText.caption),
                                      Text(booking.professional!.name,
                                          style: AppText.title),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const Divider(height: 22),
                          _row(context, context.t('confirmed_arrival'), arrival,
                              Icons.schedule_rounded),
                          const Divider(height: 22),
                          _row(context, context.t('confirmed_booking_id'), booking.id,
                              Icons.confirmation_number_rounded),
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
                    label: context.t('confirmed_track'),
                    icon: Icons.location_searching_rounded,
                    onPressed: () => context.pushReplacement(Routes.track(booking.id)),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: context.t('confirmed_contact'),
                          onPressed: () => showToast(
                              context, context.tr('toast_call_mock'),
                              icon: Icons.phone_rounded),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SecondaryButton(
                          label: context.t('confirmed_view'),
                          onPressed: () =>
                              context.push(Routes.bookingDetail(booking.id)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () => context.go(Routes.home),
                    child: Text(context.t('confirmed_home'),
                        style: AppText.title.copyWith(color: AppColors.inkTertiary)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.inkTertiary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.caption),
              Text(value, style: AppText.title),
            ],
          ),
        ),
      ],
    );
  }
}
