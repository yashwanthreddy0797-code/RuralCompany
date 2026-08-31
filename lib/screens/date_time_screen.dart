import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_screen.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/primary_button.dart';
import 'bookings_screen.dart' show formatShortDate;

class DateTimeScreen extends StatefulWidget {
  const DateTimeScreen({super.key});

  @override
  State<DateTimeScreen> createState() => _DateTimeScreenState();
}

class _DateTimeScreenState extends State<DateTimeScreen> {
  static const _slots = ['10–12', '12–2', '2–4', '4–6', '6–8'];

  bool _asap = false;
  DateTime? _date;
  String _slot = '';

  @override
  void initState() {
    super.initState();
    _date = DateTime.now();
  }

  bool get _valid => _asap || _slot.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));
    final isToday = _date != null && _sameDay(_date!, today);
    final isTomorrow = _date != null && _sameDay(_date!, tomorrow);

    return AppScreen(
      title: context.t('datetime_title'),
      bottomBar: BottomCtaBar(
        child: PrimaryButton(
          label: context.t('continue'),
          onPressed: _valid ? _continue : null,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ASAP
          _AsapCard(
            selected: _asap,
            onTap: () => setState(() {
              _asap = true;
              _slot = '';
            }),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Day selector
          Row(
            children: [
              Expanded(
                child: _DayChip(
                  label: context.t('today'),
                  sub: formatShortDate(today),
                  selected: !_asap && isToday,
                  onTap: () => setState(() {
                    _asap = false;
                    _date = today;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DayChip(
                  label: context.t('tomorrow'),
                  sub: formatShortDate(tomorrow),
                  selected: !_asap && isTomorrow,
                  onTap: () => setState(() {
                    _asap = false;
                    _date = tomorrow;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              _CalendarChip(
                selected: !_asap && !isToday && !isTomorrow,
                onTap: _pickDate,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          if (!_asap) ...[
            Text(context.t('datetime_pick_slot'), style: AppText.label),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final s in _slots) _SlotChip(
                  label: s,
                  selected: _slot == s,
                  onTap: () => setState(() => _slot = s),
                ),
              ],
            ),
          ],

          if (_valid) ...[
            const SizedBox(height: AppSpacing.xxl),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule_rounded, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.t('datetime_arrival_window'),
                            style: AppText.caption.copyWith(color: AppColors.primaryDark)),
                        const SizedBox(height: 2),
                        Text(
                          _asap
                              ? context.t('datetime_asap_sub')
                              : '${_dayLabel(context, isToday, isTomorrow)}, $_slot',
                          style: AppText.title.copyWith(color: AppColors.primaryDark),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _dayLabel(BuildContext context, bool isToday, bool isTomorrow) {
    if (isToday) return context.t('today');
    if (isTomorrow) return context.t('tomorrow');
    return _date != null ? formatShortDate(_date!) : context.t('today');
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _continue() {
    context.store.updateDraft((d) {
      d.isAsap = _asap;
      d.date = _asap ? DateTime.now() : _date;
      d.timeSlot = _asap ? '' : _slot;
    });
    context.push(Routes.professionals);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _AsapCard extends StatelessWidget {
  const _AsapCard({required this.selected, required this.onTap});
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.bolt_rounded, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.t('datetime_asap'), style: AppText.h3),
                  const SizedBox(height: 2),
                  Text(context.t('datetime_asap_sub'), style: AppText.supporting),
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
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.label,
    required this.sub,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final String sub;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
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
            const SizedBox(height: 2),
            Text(sub, style: AppText.caption),
          ],
        ),
      ),
    );
  }
}

class _CalendarChip extends StatelessWidget {
  const _CalendarChip({required this.selected, required this.onTap});
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Icon(Icons.calendar_month_rounded,
            color: selected ? AppColors.primary : AppColors.inkSecondary),
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(label, style: AppText.title.copyWith(
            color: selected ? Colors.white : AppColors.ink)),
      ),
    );
  }
}
