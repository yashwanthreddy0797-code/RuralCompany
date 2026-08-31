import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/service.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../util/format.dart';
import '../widgets/content_cards.dart';
import '../widgets/states.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  String _query = '';

  static const _popular = [
    'cat_electrician',
    'cat_plumbing',
    'svc_ac_service_name',
    'svc_bike_service_name',
    'svc_motor_inspection_name',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _setQuery(String q) {
    _controller.text = q;
    _controller.selection =
        TextSelection.fromPosition(TextPosition(offset: q.length));
    setState(() => _query = q);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final results =
        _query.trim().isEmpty ? <Service>[] : store.services.search(_query, context.tr);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: AppSpacing.md,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: AppColors.inkTertiary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  onChanged: (v) => setState(() => _query = v),
                  textInputAction: TextInputAction.search,
                  style: AppText.body.copyWith(color: AppColors.ink),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: context.t('search_hint'),
                    hintStyle: AppText.body.copyWith(color: AppColors.inkQuaternary),
                  ),
                ),
              ),
              if (_query.isNotEmpty)
                GestureDetector(
                  onTap: () => _setQuery(''),
                  child: const Icon(Icons.close_rounded,
                      color: AppColors.inkTertiary, size: 20),
                ),
            ],
          ),
        ),
      ),
      body: _query.trim().isEmpty
          ? _suggestions()
          : results.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: context.t('search_no_results'),
                  message: context.t('search_no_results_sub'),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.screenH),
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final s = results[i];
                    return ServiceListTile(
                      service: s,
                      priceLabel: servicePriceLabel(s, context.tr),
                      onTap: () {
                        context.store.addRecentSearch(context.tr(s.nameKey));
                        context.push(Routes.service(s.id));
                      },
                    );
                  },
                ),
    );
  }

  Widget _suggestions() {
    final recents = context.watchStore.recentSearches;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenH),
      children: [
        if (recents.isNotEmpty) ...[
          Text(context.t('search_recent'), style: AppText.label),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in recents)
                _chip(r, Icons.history_rounded, () => _setQuery(r)),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
        Text(context.t('search_popular'), style: AppText.label),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final key in _popular)
              _chip(context.t(key), Icons.trending_up_rounded,
                  () => _setQuery(context.t(key))),
          ],
        ),
      ],
    );
  }

  Widget _chip(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: AppColors.inkTertiary),
            const SizedBox(width: 6),
            Text(label, style: AppText.supporting.copyWith(
                color: AppColors.inkSecondary, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
