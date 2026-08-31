import 'package:flutter/material.dart';

import '../models/professional.dart';
import '../models/service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import 'app_card.dart';
import 'pro_avatar.dart';
import 'rating_stars.dart';

/// Small category tile for the Home quick grid.
class CategoryIconTile extends StatelessWidget {
  const CategoryIconTile({super.key, required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: AppColors.primary, size: 27),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 66,
            child: Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(
                  color: AppColors.inkSecondary, fontWeight: FontWeight.w600, height: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Service row used in category detail and search.
class ServiceListTile extends StatelessWidget {
  const ServiceListTile({
    super.key,
    required this.service,
    required this.priceLabel,
    required this.onTap,
  });

  final Service service;
  final String priceLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.surfaceSunken,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(service.icon, color: AppColors.primary, size: 23),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t(service.nameKey),
                    style: AppText.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(context.t(service.descriptionKey),
                    style: AppText.supporting, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Text(priceLabel,
                    style: AppText.supporting.copyWith(
                        color: AppColors.primaryDark, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.inkQuaternary),
        ],
      ),
    );
  }
}

/// Larger popular-service card for the Home horizontal list.
class PopularServiceCard extends StatelessWidget {
  const PopularServiceCard({
    super.key,
    required this.service,
    required this.priceLabel,
    required this.onTap,
  });

  final Service service;
  final String priceLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 158,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(service.icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(height: 12),
            Text(context.t(service.nameKey),
                style: AppText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 6),
            Text(priceLabel,
                style: AppText.supporting.copyWith(
                    color: AppColors.primaryDark, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

/// Rich professional card used in the marketplace list.
class ProfessionalCard extends StatelessWidget {
  const ProfessionalCard({
    super.key,
    required this.professional,
    required this.priceLabel,
    required this.onSelect,
    required this.onTap,
  });

  final Professional professional;
  final String priceLabel;
  final VoidCallback onSelect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = professional;
    final arrival = '${context.t(p.arrivalDayKey)}, ${p.arrivalSlot}';
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProAvatar(professional: p, size: 54),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(p.name,
                              style: AppText.h3,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.verified_rounded,
                            size: 17, color: AppColors.verified),
                      ],
                    ),
                    const SizedBox(height: 4),
                    RatingLabel(
                      rating: p.rating,
                      reviewCount: p.reviewCount,
                      reviewWord: context.t('pros_reviews'),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${p.jobsCompleted} ${context.t('jobs')}  ·  ${p.yearsExperience} ${context.t('years_exp')}',
                      style: AppText.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              _meta(Icons.near_me_rounded,
                  '${p.distanceKm.toStringAsFixed(1)} ${context.t('km_away')}'),
              const SizedBox(width: 16),
              Expanded(
                child: _meta(Icons.schedule_rounded, arrival),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('from'), style: AppText.caption),
                    Text(priceLabel,
                        style: AppText.h3.copyWith(color: AppColors.primaryDark)),
                  ],
                ),
              ),
              _SelectButton(label: context.t('pros_select'), onTap: onSelect),
            ],
          ),
        ],
      ),
    );
  }

  Widget _meta(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.inkTertiary),
        const SizedBox(width: 5),
        Flexible(
          child: Text(text,
              style: AppText.supporting, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

class _SelectButton extends StatelessWidget {
  const _SelectButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          child: Text(label, style: AppText.button.copyWith(fontSize: 14)),
        ),
      ),
    );
  }
}
