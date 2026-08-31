import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class TimelineStep {
  const TimelineStep(this.stage, this.label);
  final TrackStage stage;
  final String label;
}

/// Vertical status timeline used in tracking and booking details.
class BookingTimeline extends StatelessWidget {
  const BookingTimeline({
    super.key,
    required this.steps,
    required this.current,
  });

  final List<TimelineStep> steps;
  final TrackStage current;

  @override
  Widget build(BuildContext context) {
    final currentIndex = steps.indexWhere((s) => s.stage == current);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          _row(steps[i], i, currentIndex, i == steps.length - 1),
      ],
    );
  }

  Widget _row(TimelineStep step, int index, int currentIndex, bool isLast) {
    final done = index < currentIndex;
    final active = index == currentIndex;
    final reached = index <= currentIndex;
    final color = reached ? AppColors.primary : AppColors.borderStrong;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: reached ? AppColors.primary : AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: done
                    ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                    : active
                        ? const Center(
                            child: CircleAvatar(radius: 4, backgroundColor: Colors.white))
                        : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: index < currentIndex ? AppColors.primary : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 22, top: 3),
            child: Text(
              step.label,
              style: (active ? AppText.bodyStrong : AppText.body).copyWith(
                color: reached ? AppColors.ink : AppColors.inkTertiary,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
