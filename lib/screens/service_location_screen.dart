import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_card.dart';
import '../widgets/app_screen.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/map_preview.dart';
import '../widgets/primary_button.dart';
import 'address_list_screen.dart';

class ServiceLocationScreen extends StatelessWidget {
  const ServiceLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final draft = store.draft;
    final address = store.selectedAddress;
    final place = store.place;
    final tier = address?.tier ?? place.tier;

    return AppScreen(
      title: context.t('svc_loc_title'),
      bottomBar: BottomCtaBar(
        child: PrimaryButton(
          label: context.t('continue'),
          onPressed: () {
            store.updateDraft((d) {
              d.address = address;
              d.place = place;
            });
            context.push(Routes.dateTime);
          },
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MapPreview(label: place.name, height: 160),
          const SizedBox(height: AppSpacing.lg),

          // Coverage
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.successSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t('svc_loc_coverage'),
                          style: AppText.title.copyWith(color: AppColors.success)),
                      const SizedBox(height: 2),
                      Text(context.t(tier.availabilityKey),
                          style: AppText.supporting.copyWith(color: AppColors.success)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          if (address != null)
            AddressCard(address: address, selected: true, showActions: false)
          else
            _NoAddress(),

          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push(Routes.location),
                  style: _outlineStyle(),
                  icon: const Icon(Icons.place_outlined, size: 18),
                  label: Text(context.t('svc_loc_change')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push(Routes.addressForm),
                  style: _outlineStyle(),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(context.t('svc_loc_add')),
                ),
              ),
            ],
          ),
          if (draft != null && draft.service.categoryId == 'business') ...[
            const SizedBox(height: 16),
            _FarNote(),
          ],
        ],
      ),
    );
  }

  ButtonStyle _outlineStyle() => OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      );
}

class _NoAddress extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.push(Routes.addressForm),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.add_location_alt_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t('address_add'), style: AppText.title),
                const SizedBox(height: 2),
                Text(context.t('address_empty_sub'), style: AppText.supporting),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.inkQuaternary),
        ],
      ),
    );
  }
}

class _FarNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_rounded, color: AppColors.warning, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(context.t('svc_loc_coverage_far'),
                style: AppText.supporting.copyWith(color: AppColors.warning)),
          ),
        ],
      ),
    );
  }
}
