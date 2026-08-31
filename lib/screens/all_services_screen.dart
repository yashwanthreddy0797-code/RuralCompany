import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/mock_data.dart';
import '../models/service.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_card.dart';
import '../widgets/app_screen.dart';

class AllServicesScreen extends StatelessWidget {
  const AllServicesScreen({super.key});

  static const _sectionOrder = [
    'services_section_home',
    'services_section_appliances',
    'services_section_vehicles',
    'services_section_agriculture',
    'services_section_business',
  ];

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<ServiceCategory>>{};
    for (final c in MockData.categories) {
      grouped.putIfAbsent(c.section, () => []).add(c);
    }

    return AppScreen(
      title: context.t('services_title'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => context.push(Routes.search),
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded, color: AppColors.inkTertiary),
                  const SizedBox(width: 10),
                  Text(context.t('services_search_hint'),
                      style: AppText.body.copyWith(color: AppColors.inkQuaternary)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          for (final section in _sectionOrder)
            if (grouped[section] != null) ...[
              Text(context.t(section), style: AppText.label.copyWith(
                  color: AppColors.inkSecondary)),
              const SizedBox(height: 12),
              ...grouped[section]!.map((c) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _CategoryRow(category: c),
                  )),
              const SizedBox(height: AppSpacing.lg),
            ],
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category});
  final ServiceCategory category;

  @override
  Widget build(BuildContext context) {
    final count = MockData.services
        .where((s) => s.categoryId == category.id)
        .length;
    return AppCard(
      onTap: () => context.push(Routes.category(category.id)),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(category.icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t(category.nameKey), style: AppText.title),
                const SizedBox(height: 2),
                Text('$count · ${context.t(category.subtitleKey)}',
                    style: AppText.supporting,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.inkQuaternary),
        ],
      ),
    );
  }
}
