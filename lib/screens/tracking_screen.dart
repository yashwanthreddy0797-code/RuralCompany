import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/enums.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_card.dart';
import '../widgets/app_screen.dart';
import '../widgets/booking_timeline.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/feedback.dart';
import '../widgets/map_preview.dart';
import '../widgets/pro_avatar.dart';
import '../widgets/primary_button.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final store = context.store;
      final b = store.bookingById(widget.bookingId);
      if (b != null && b.trackStage.index < TrackStage.onWay.index) {
        store.setTrackStage(widget.bookingId, TrackStage.onWay);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final b = store.bookingById(widget.bookingId);
    if (b == null || b.professional == null) {
      return AppScreen(title: context.t('track_title'), child: const SizedBox.shrink());
    }
    final steps = _steps(context);

    return AppScreen(
      title: context.t('track_title'),
      bottomBar: BottomCtaBar(
        child: PrimaryButton(
          label: context.t('track_start_service'),
          icon: Icons.play_circle_outline_rounded,
          onPressed: () {
            store.setTrackStage(widget.bookingId, TrackStage.started);
            context.pushReplacement(Routes.progress(widget.bookingId));
          },
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MapPreview(label: b.place?.name ?? store.place.name, height: 190, showRoute: true),
          const SizedBox(height: AppSpacing.lg),

          // Professional + ETA
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    ProAvatar(professional: b.professional!, size: 52),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(b.professional!.name, style: AppText.h3,
                                    maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.verified_rounded,
                                  size: 16, color: AppColors.verified),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(context.t('track_status_on_way'),
                              style: AppText.supporting.copyWith(
                                  color: AppColors.warning, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Text('18', style: AppText.h2.copyWith(color: AppColors.primaryDark)),
                          Text(context.t('track_min'), style: AppText.caption),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _action(context, Icons.phone_rounded, context.t('track_call'),
                          () => showToast(context, context.tr('toast_call_mock'),
                              icon: Icons.phone_rounded)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _action(context, Icons.chat_bubble_outline_rounded,
                          context.t('track_message'),
                          () => showToast(context, context.tr('toast_message_mock'),
                              icon: Icons.chat_bubble_rounded)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BookingTimeline(steps: steps, current: b.trackStage),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton.icon(
              onPressed: () => showToast(context, context.tr('track_share'),
                  icon: Icons.share_rounded),
              icon: const Icon(Icons.share_rounded, size: 18),
              label: Text(context.t('track_share')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _action(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }

  List<TimelineStep> _steps(BuildContext context) => [
        TimelineStep(TrackStage.confirmed, context.t('track_status_confirmed')),
        TimelineStep(TrackStage.assigned, context.t('track_status_assigned')),
        TimelineStep(TrackStage.onWay, context.t('track_status_on_way')),
        TimelineStep(TrackStage.arrived, context.t('track_status_arrived')),
        TimelineStep(TrackStage.started, context.t('track_status_started')),
        TimelineStep(TrackStage.completed, context.t('track_status_completed')),
      ];
}
