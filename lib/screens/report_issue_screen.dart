import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_screen.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/primary_button.dart';
import '../widgets/selectable_chip.dart';

class ReportIssueScreen extends StatefulWidget {
  const ReportIssueScreen({super.key, this.bookingId});
  final String? bookingId;

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  final _controller = TextEditingController();
  String? _selected;
  bool _submitted = false;

  static const _issues = [
    'issue_not_arrive',
    'issue_incomplete',
    'issue_overcharged',
    'issue_damage',
    'issue_quality',
    'issue_other',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) return _success(context);

    return AppScreen(
      title: context.t('issue_title'),
      subtitle: context.t('issue_sub'),
      bottomBar: BottomCtaBar(
        child: PrimaryButton(
          label: context.t('issue_submit'),
          onPressed: _selected == null
              ? null
              : () => setState(() => _submitted = true),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final k in _issues)
                SelectableChip(
                  label: context.t(k),
                  selected: _selected == k,
                  onTap: () => setState(() => _selected = k),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(context.t('issue_details'), style: AppText.label),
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
              maxLines: 4,
              style: AppText.body.copyWith(color: AppColors.ink),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(12),
                hintText: context.t('issue_details_hint'),
                hintStyle: AppText.body.copyWith(color: AppColors.inkQuaternary),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.border),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.add_a_photo_rounded, size: 18),
            label: Text(context.t('issue_add_photos')),
          ),
        ],
      ),
    );
  }

  Widget _success(BuildContext context) {
    return AppScreen(
      title: context.t('issue_title'),
      showBack: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(
          children: [
            Container(
              width: 88, height: 88,
              decoration: const BoxDecoration(
                  color: AppColors.successSoft, shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded,
                  size: 52, color: AppColors.success),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(context.t('issue_received_title'),
                style: AppText.h2, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(context.t('issue_received_sub'),
                style: AppText.body, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(
              label: context.t('done'),
              expand: false,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}
