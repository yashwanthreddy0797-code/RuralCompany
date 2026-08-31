import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.label, this.compact = false});
  final String? label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 8, vertical: compact ? 2 : 4),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified_rounded, size: 14, color: AppColors.verified),
          if (label != null) ...[
            const SizedBox(width: 4),
            Text(label!, style: AppText.caption.copyWith(
              color: AppColors.primaryDark, fontWeight: FontWeight.w700)),
          ],
        ],
      ),
    );
  }
}

/// Small pill for a trust signal (icon + short text).
class TrustPill extends StatelessWidget {
  const TrustPill({super.key, required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.successSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.success),
          const SizedBox(width: 6),
          Text(label, style: AppText.caption.copyWith(
            color: AppColors.success, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, required this.label});
  final BookingStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      BookingStatus.confirmed => (AppColors.infoSoft, AppColors.info),
      BookingStatus.onTheWay => (AppColors.warningSoft, AppColors.warning),
      BookingStatus.inProgress => (AppColors.warningSoft, AppColors.warning),
      BookingStatus.completed => (AppColors.successSoft, AppColors.success),
      BookingStatus.cancelled => (AppColors.surfaceSunken, AppColors.inkTertiary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: AppText.caption.copyWith(color: fg, fontWeight: FontWeight.w700)),
    );
  }
}

class AvailabilityChip extends StatelessWidget {
  const AvailabilityChip({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.successSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7, height: 7,
            decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(label,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(
                    color: AppColors.success, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.ink.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.science_rounded, size: 12, color: AppColors.inkTertiary),
          const SizedBox(width: 4),
          Text(label, style: AppText.caption.copyWith(
            color: AppColors.inkTertiary, fontWeight: FontWeight.w700, fontSize: 11)),
        ],
      ),
    );
  }
}
