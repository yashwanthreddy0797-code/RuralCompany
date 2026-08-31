import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_screen.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/feedback.dart';
import '../widgets/primary_button.dart';
import 'bookings_screen.dart' show formatShortDate;

class RescheduleScreen extends StatefulWidget {
  const RescheduleScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  State<RescheduleScreen> createState() => _RescheduleScreenState();
}

class _RescheduleScreenState extends State<RescheduleScreen> {
  static const _slots = ['10–12', '12–2', '2–4', '4–6', '6–8'];
  DateTime _date = DateTime.now();
  String _slot = '';

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));

    return AppScreen(
      title: context.t('reschedule_title'),
      bottomBar: BottomCtaBar(
        child: PrimaryButton(
          label: context.t('save'),
          onPressed: _slot.isEmpty
              ? null
              : () {
                  context.store.rescheduleBooking(widget.bookingId, _date, _slot);
                  showToast(context, context.tr('reschedule_updated'),
                      icon: Icons.check_circle_rounded);
                  context.pop();
                },
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _dayChip(context.t('today'), formatShortDate(today), today)),
              const SizedBox(width: 12),
              Expanded(child: _dayChip(context.t('tomorrow'), formatShortDate(tomorrow), tomorrow)),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(context.t('datetime_pick_slot'), style: AppText.label),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final s in _slots)
                GestureDetector(
                  onTap: () => setState(() => _slot = s),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    decoration: BoxDecoration(
                      color: _slot == s ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _slot == s ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(s, style: AppText.title.copyWith(
                        color: _slot == s ? Colors.white : AppColors.ink)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dayChip(String label, String sub, DateTime date) {
    final selected = _date.day == date.day && _date.month == date.month;
    return GestureDetector(
      onTap: () => setState(() => _date = date),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(label, style: AppText.title.copyWith(
                color: selected ? AppColors.primaryDark : AppColors.ink)),
            Text(sub, style: AppText.caption),
          ],
        ),
      ),
    );
  }
}
