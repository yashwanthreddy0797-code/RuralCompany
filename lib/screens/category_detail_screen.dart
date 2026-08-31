import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../util/format.dart';
import '../widgets/app_screen.dart';
import '../widgets/content_cards.dart';
import '../widgets/states.dart';

class CategoryDetailScreen extends StatelessWidget {
  const CategoryDetailScreen({super.key, required this.categoryId});
  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final category = store.services.categoryById(categoryId);
    if (category == null) {
      return AppScreen(
        title: context.t('services_title'),
        child: EmptyState(
          icon: Icons.search_off_rounded,
          title: context.t('search_no_results'),
          message: context.t('search_no_results_sub'),
        ),
      );
    }
    final services = store.services.forCategory(categoryId);

    return AppScreen(
      title: context.t(category.nameKey),
      subtitle: context.t(category.subtitleKey),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final s in services) ...[
            ServiceListTile(
              service: s,
              priceLabel: servicePriceLabel(s, context.tr),
              onTap: () => context.push(Routes.service(s.id)),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: AppSpacing.sm),
          _NotSureCard(),
        ],
      ),
    );
  }
}

class _NotSureCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primarySofter,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          const Icon(Icons.help_outline_rounded, color: AppColors.primary, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t('service_not_sure'), style: AppText.title),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => context.push(Routes.notSure),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(context.t('service_describe_problem'),
                          style: AppText.title.copyWith(color: AppColors.primary)),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_rounded,
                          size: 18, color: AppColors.primary),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
