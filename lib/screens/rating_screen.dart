import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_screen.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/feedback.dart';
import '../widgets/pro_avatar.dart';
import '../widgets/primary_button.dart';
import '../widgets/rating_stars.dart';
import '../widgets/selectable_chip.dart';

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int _rating = 5;
  final Set<String> _tags = {};
  final _controller = TextEditingController();

  static const _tagKeys = [
    'rating_tag_professional',
    'rating_tag_on_time',
    'rating_tag_quality',
    'rating_tag_fair_price',
    'rating_tag_clean',
    'rating_tag_communication',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = context.watchStore.bookingById(widget.bookingId);
    return AppScreen(
      title: context.t('rating_title'),
      bottomBar: BottomCtaBar(
        child: PrimaryButton(
          label: context.t('rating_submit'),
          onPressed: () {
            context.store.submitReview(
                widget.bookingId, _rating.toDouble(), _tags.toList(), _controller.text.trim());
            showToast(context, context.tr('rating_thanks'),
                icon: Icons.star_rounded);
            context.go(Routes.bookings);
          },
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (b?.professional != null)
            Center(
              child: Column(
                children: [
                  ProAvatar(professional: b!.professional!, size: 64),
                  const SizedBox(height: 10),
                  Text(b.professional!.name, style: AppText.h3),
                  Text(context.t(b.service.nameKey), style: AppText.supporting),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.xl),
          Center(child: Text(context.t('rating_sub'),
              style: AppText.body, textAlign: TextAlign.center)),
          const SizedBox(height: AppSpacing.lg),
          StarSelector(value: _rating, onChanged: (v) => setState(() => _rating = v)),
          const SizedBox(height: AppSpacing.xxl),
          Text(context.t('rating_question'), style: AppText.h3),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final k in _tagKeys)
                SelectableChip(
                  label: context.t(k),
                  selected: _tags.contains(k),
                  onTap: () => setState(() {
                    if (!_tags.remove(k)) _tags.add(k);
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(context.t('rating_tell_more'), style: AppText.label),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.all(6),
            child: TextField(
              controller: _controller,
              maxLines: 3,
              style: AppText.body.copyWith(color: AppColors.ink),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(12),
                hintText: context.t('rating_tell_more'),
                hintStyle: AppText.body.copyWith(color: AppColors.inkQuaternary),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => showToast(context, context.tr('toast_added_photo'),
                icon: Icons.check_circle_rounded),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.border),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.add_a_photo_rounded, size: 18),
            label: Text(context.t('rating_add_photo')),
          ),
        ],
      ),
    );
  }
}
