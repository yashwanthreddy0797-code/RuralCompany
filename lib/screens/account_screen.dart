import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_card.dart';
import '../widgets/feedback.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: AppSpacing.screenH,
        title: Text(context.t('account_title'), style: AppText.h2),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenH),
        physics: const BouncingScrollPhysics(),
        children: [
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_rounded,
                      color: AppColors.primary, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t('account_guest'), style: AppText.h3),
                      const SizedBox(height: 2),
                      Text(context.t('account_guest_sub'), style: AppText.supporting),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Sign-in hint (future auth)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primarySofter,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
            ),
            child: Row(
              children: [
                const Icon(Icons.sync_rounded, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(context.t('account_signin_hint'),
                      style: AppText.supporting.copyWith(color: AppColors.primaryDark)),
                ),
                TextButton(
                  onPressed: () => showToast(
                      context, context.t('account_signin_soon'),
                      icon: Icons.info_rounded),
                  child: Text(context.t('get_started'),
                      style: AppText.supporting.copyWith(
                          color: AppColors.primary, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _MenuGroup(items: [
            _MenuItem(Icons.location_on_outlined, context.t('account_my_addresses'),
                () => context.push(Routes.address)),
            _MenuItem(Icons.bookmark_border_rounded, context.t('account_saved_services'),
                () => context.push(Routes.services)),
            _MenuItem(Icons.translate_rounded, context.t('account_language'),
                () => context.push(Routes.language),
                trailing: store.language.nativeLabel),
            _MenuItem(Icons.notifications_none_rounded, context.t('account_notifications'),
                () => context.go(Routes.activity)),
          ]),
          const SizedBox(height: 14),
          _MenuGroup(items: [
            _MenuItem(Icons.help_outline_rounded, context.t('account_help'),
                () => context.push(Routes.help)),
            _MenuItem(Icons.description_outlined, context.t('account_terms'),
                () => showToast(context, context.t('account_terms'))),
            _MenuItem(Icons.privacy_tip_outlined, context.t('account_privacy'),
                () => showToast(context, context.t('account_privacy'))),
          ]),
          const SizedBox(height: AppSpacing.xxl),
          Center(
            child: Text('${context.t('app_name')} · v0.1.0',
                style: AppText.caption),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  _MenuItem(this.icon, this.label, this.onTap, {this.trailing});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailing;
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.items});
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            InkWell(
              onTap: items[i].onTap,
              borderRadius: BorderRadius.vertical(
                top: i == 0 ? const Radius.circular(16) : Radius.zero,
                bottom: i == items.length - 1 ? const Radius.circular(16) : Radius.zero,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                child: Row(
                  children: [
                    Icon(items[i].icon, size: 22, color: AppColors.inkSecondary),
                    const SizedBox(width: 14),
                    Expanded(child: Text(items[i].label, style: AppText.title)),
                    if (items[i].trailing != null)
                      Text(items[i].trailing!, style: AppText.supporting),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right_rounded,
                        color: AppColors.inkQuaternary),
                  ],
                ),
              ),
            ),
            if (i != items.length - 1)
              const Divider(height: 1, indent: 52),
          ],
        ],
      ),
    );
  }
}
