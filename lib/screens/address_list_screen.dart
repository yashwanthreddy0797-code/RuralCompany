import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/address.dart';
import '../models/enums.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_card.dart';
import '../widgets/app_screen.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/primary_button.dart';
import '../widgets/states.dart';

class AddressListScreen extends StatelessWidget {
  const AddressListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final addresses = store.addresses;

    return AppScreen(
      title: context.t('account_my_addresses'),
      scrollable: addresses.isNotEmpty,
      padding: addresses.isEmpty
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(AppSpacing.screenH, AppSpacing.lg,
              AppSpacing.screenH, AppSpacing.xxxl),
      bottomBar: BottomCtaBar(
        child: PrimaryButton(
          label: context.t('address_add'),
          icon: Icons.add_rounded,
          onPressed: () => context.push(Routes.addressForm),
        ),
      ),
      child: addresses.isEmpty
          ? EmptyState(
              icon: Icons.location_on_outlined,
              title: context.t('address_empty_title'),
              message: context.t('address_empty_sub'),
            )
          : Column(
              children: [
                for (final a in addresses) ...[
                  AddressCard(
                    address: a,
                    selected: store.selectedAddress?.id == a.id,
                    onTap: () => store.selectAddress(a.id),
                    onEdit: () => context.push(Routes.addressForm, extra: a),
                    onDelete: () => store.removeAddress(a.id),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }
}

class AddressCard extends StatelessWidget {
  const AddressCard({
    super.key,
    required this.address,
    this.selected = false,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.showActions = true,
  });

  final Address address;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    final label = context.t(address.saveAs.labelKey);
    return AppCard(
      onTap: onTap,
      borderColor: selected ? AppColors.primary : AppColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_icon(address.saveAs), size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(label, style: AppText.title),
              const Spacer(),
              if (selected)
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.primary, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(address.fullName,
              style: AppText.bodyStrong.copyWith(color: AppColors.ink)),
          const SizedBox(height: 2),
          Text(address.fullLine, style: AppText.supporting),
          if (address.phone.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(address.phone, style: AppText.supporting),
          ],
          if (showActions) ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 6),
            Row(
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(context.t('edit')),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: Text(context.t('remove')),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  IconData _icon(SaveAsLabel l) => switch (l) {
        SaveAsLabel.home => Icons.home_rounded,
        SaveAsLabel.work => Icons.work_outline_rounded,
        SaveAsLabel.other => Icons.place_rounded,
      };
}
