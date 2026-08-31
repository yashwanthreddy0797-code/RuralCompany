import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../i18n/app_language.dart';
import '../models/review.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_card.dart';
import '../widgets/app_screen.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/pro_avatar.dart';
import '../widgets/rating_stars.dart';
import '../widgets/states.dart';

class ProfessionalProfileScreen extends StatelessWidget {
  const ProfessionalProfileScreen({
    super.key,
    required this.professionalId,
    this.inFlow = false,
  });

  final String professionalId;
  final bool inFlow;

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final p = store.professionals.byId(professionalId);
    if (p == null) {
      return AppScreen(
        title: context.t('pro_about'),
        child: EmptyState(
          icon: Icons.person_off_rounded,
          title: context.t('search_no_results'),
          message: context.t('search_no_results_sub'),
        ),
      );
    }
    final catName =
        context.t(store.services.categoryById(p.categoryIds.first)?.nameKey ?? '');

    return AppScreen(
      title: p.name,
      bottomBar: BottomCtaBar(
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () {
            if (inFlow && store.draft != null) {
              store.updateDraft((d) => d.professional = p);
              context.push(Routes.summary);
            } else {
              context.push(Routes.category(p.categoryIds.first));
            }
          },
          child: Text('${context.t('pro_book_with')} ${p.name.split(' ').first}',
              style: AppText.button),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProAvatar(professional: p, size: 68),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(p.name, style: AppText.h2,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.verified_rounded,
                            size: 20, color: AppColors.verified),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(catName, style: AppText.body),
                    const SizedBox(height: 6),
                    RatingLabel(
                      rating: p.rating,
                      reviewCount: p.reviewCount,
                      reviewWord: context.t('pros_reviews'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // Stats
          AppCard(
            child: Row(
              children: [
                _stat(context, '${p.jobsCompleted}', context.t('pro_jobs_completed')),
                _divider(),
                _stat(context, '${p.yearsExperience}+', context.t('years_exp')),
                _divider(),
                _stat(context, p.rating.toStringAsFixed(1), context.t('pros_reviews')),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          _sectionTitle(context, context.t('pro_about')),
          const SizedBox(height: 8),
          Text(p.bio, style: AppText.body),

          const SizedBox(height: AppSpacing.xl),
          _sectionTitle(context, context.t('pro_skills')),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final s in p.skills) _tag(s)],
          ),

          const SizedBox(height: AppSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _iconInfo(context, Icons.translate_rounded,
                    context.t('pro_languages'),
                    p.languageCodes
                        .map((c) => AppLanguage.fromCode(c).nativeLabel)
                        .join(', ')),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _iconInfo(context, Icons.map_rounded,
                    context.t('pro_areas_served'), p.areasServed.join(', ')),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),
          _sectionTitle(context, context.t('pro_trust')),
          const SizedBox(height: 10),
          _trustRow(context, Icons.badge_rounded, context.t('pro_identity_verified')),
          _trustRow(context, Icons.workspace_premium_rounded, context.t('pro_skill_verified')),
          _trustRow(context, Icons.shield_rounded, context.t('pro_background_check')),
          _trustRow(context, Icons.support_agent_rounded, context.t('pro_platform_support')),

          const SizedBox(height: AppSpacing.xl),
          _sectionTitle(context, '${context.t('pro_reviews')} (${p.reviewCount})'),
          const SizedBox(height: 12),
          for (final r in p.reviews) ...[
            _ReviewCard(review: r),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppText.h2.copyWith(color: AppColors.primaryDark)),
          const SizedBox(height: 2),
          Text(label, style: AppText.caption, textAlign: TextAlign.center,
              maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _divider() =>
      Container(width: 1, height: 40, color: AppColors.divider);

  Widget _sectionTitle(BuildContext context, String t) =>
      Text(t, style: AppText.h3);

  Widget _tag(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceSunken,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(label, style: AppText.supporting.copyWith(
            color: AppColors.inkSecondary, fontWeight: FontWeight.w600)),
      );

  Widget _iconInfo(BuildContext context, IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.inkTertiary),
            const SizedBox(width: 6),
            Text(label, style: AppText.label.copyWith(color: AppColors.inkSecondary)),
          ],
        ),
        const SizedBox(height: 6),
        Text(value, style: AppText.supporting.copyWith(color: AppColors.ink)),
      ],
    );
  }

  Widget _trustRow(BuildContext context, IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.successSoft,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(Icons.check_rounded, size: 18, color: AppColors.success),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppText.body.copyWith(color: AppColors.ink))),
          Icon(icon, size: 18, color: AppColors.inkQuaternary),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});
  final Review review;
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primarySoft,
                child: Text(review.author[0],
                    style: AppText.title.copyWith(color: AppColors.primary)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.author, style: AppText.title),
                    Text(review.timeAgo, style: AppText.caption),
                  ],
                ),
              ),
              StarRow(rating: review.rating, size: 15),
            ],
          ),
          const SizedBox(height: 10),
          Text(review.text, style: AppText.body),
          if (review.serviceLabel != null) ...[
            const SizedBox(height: 8),
            Text(review.serviceLabel!,
                style: AppText.caption.copyWith(
                    color: AppColors.primary, fontWeight: FontWeight.w700)),
          ],
        ],
      ),
    );
  }
}
