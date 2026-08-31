import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/professional.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../util/format.dart';
import '../widgets/app_screen.dart';
import '../widgets/content_cards.dart';
import '../widgets/states.dart';

enum _Sort { recommended, earliest, closest, topRated, lowestPrice, experienced }

class ProfessionalsScreen extends StatefulWidget {
  const ProfessionalsScreen({super.key});

  @override
  State<ProfessionalsScreen> createState() => _ProfessionalsScreenState();
}

class _ProfessionalsScreenState extends State<ProfessionalsScreen> {
  _Sort _sort = _Sort.recommended;

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final draft = store.draft;
    if (draft == null) {
      return AppScreen(
        title: context.t('pros_title'),
        child: EmptyState(
          icon: Icons.person_search_rounded,
          title: context.t('pros_title'),
          message: context.t('search_no_results_sub'),
        ),
      );
    }

    final basePrice = draft.service.basePrice;
    final pros = [...store.professionalsForService(draft.service)];
    _applySort(pros);

    return AppScreen(
      title: context.t('pros_title'),
      subtitle: context.t(draft.service.nameKey),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _sortChip(_Sort.recommended, 'recommended'),
                _sortChip(_Sort.earliest, 'pros_filter_earliest'),
                _sortChip(_Sort.closest, 'pros_filter_closest'),
                _sortChip(_Sort.topRated, 'pros_filter_top_rated'),
                _sortChip(_Sort.lowestPrice, 'pros_filter_lowest_price'),
                _sortChip(_Sort.experienced, 'pros_filter_experienced'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final p in pros) ...[
            ProfessionalCard(
              professional: p,
              priceLabel: rupees(basePrice),
              onSelect: () {
                context.store.updateDraft((d) => d.professional = p);
                context.push(Routes.summary);
              },
              onTap: () => context.push(Routes.professional(p.id), extra: true),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _sortChip(_Sort sort, String labelKey) {
    final selected = _sort == sort;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _sort = sort),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
                color: selected ? AppColors.primary : AppColors.border),
          ),
          child: Text(context.t(labelKey),
              style: AppText.supporting.copyWith(
                color: selected ? Colors.white : AppColors.inkSecondary,
                fontWeight: FontWeight.w600,
              )),
        ),
      ),
    );
  }

  void _applySort(List<Professional> pros) {
    switch (_sort) {
      case _Sort.recommended:
        pros.sort((a, b) => b.rating.compareTo(a.rating));
      case _Sort.earliest:
        pros.sort((a, b) => a.arrivalDayKey.compareTo(b.arrivalDayKey));
      case _Sort.closest:
        pros.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      case _Sort.topRated:
        pros.sort((a, b) => b.rating.compareTo(a.rating));
      case _Sort.lowestPrice:
        break;
      case _Sort.experienced:
        pros.sort((a, b) => b.yearsExperience.compareTo(a.yearsExperience));
    }
  }
}
