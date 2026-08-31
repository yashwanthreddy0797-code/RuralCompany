import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Compact rating display: ★ 4.9
class RatingLabel extends StatelessWidget {
  const RatingLabel({super.key, required this.rating, this.reviewCount, this.reviewWord});
  final double rating;
  final int? reviewCount;
  final String? reviewWord;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 16, color: AppColors.star),
        const SizedBox(width: 3),
        Text(rating.toStringAsFixed(1),
            style: AppText.supporting.copyWith(
                color: AppColors.ink, fontWeight: FontWeight.w700)),
        if (reviewCount != null) ...[
          const SizedBox(width: 4),
          Text('($reviewCount${reviewWord != null ? ' $reviewWord' : ''})',
              style: AppText.caption),
        ],
      ],
    );
  }
}

/// Row of star icons (display only).
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.rating, this.size = 14});
  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < rating.round();
        return Icon(
          filled ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: filled ? AppColors.star : AppColors.borderStrong,
        );
      }),
    );
  }
}

/// Large interactive star selector for the review screen.
class StarSelector extends StatelessWidget {
  const StarSelector({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (i) {
        final idx = i + 1;
        final filled = idx <= value;
        return GestureDetector(
          onTap: () => onChanged(idx),
          behavior: HitTestBehavior.opaque,
          child: AnimatedScale(
            scale: filled ? 1.0 : 0.92,
            duration: const Duration(milliseconds: 150),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(
                filled ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 44,
                color: filled ? AppColors.star : AppColors.borderStrong,
              ),
            ),
          ),
        );
      }),
    );
  }
}
