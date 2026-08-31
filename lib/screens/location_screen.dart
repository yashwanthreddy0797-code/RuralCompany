import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/mock_data.dart';
import '../models/app_location.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_card.dart';
import '../widgets/app_screen.dart';
import '../widgets/feedback.dart';
import '../widgets/map_preview.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  String _query = '';
  bool _detecting = false;

  @override
  Widget build(BuildContext context) {
    final results = MockData.places
        .where((p) =>
            _query.isEmpty ||
            p.name.toLowerCase().contains(_query.toLowerCase()) ||
            p.region.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return AppScreen(
      title: context.t('location_title'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search
          Container(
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
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _query = v),
                    style: AppText.body.copyWith(color: AppColors.ink),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: context.t('location_search_hint'),
                      hintStyle: AppText.body.copyWith(color: AppColors.inkQuaternary),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Use current location
          AppCard(
            onTap: _detecting ? null : _detect,
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _detecting
                      ? const Padding(
                          padding: EdgeInsets.all(11),
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        )
                      : const Icon(Icons.my_location_rounded, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          _detecting
                              ? context.t('location_detecting')
                              : context.t('location_current'),
                          style: AppText.title),
                      if (!_detecting) ...[
                        const SizedBox(height: 2),
                        Text(context.t('location_current_sub'), style: AppText.supporting),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
          MapPreview(
            label: context.watchStore.place.name,
            height: 150,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.radio_button_checked_rounded,
                  size: 14, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(context.t('location_service_radius'), style: AppText.caption),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),
          Text(context.t('location_recent'), style: AppText.label),
          const SizedBox(height: 10),
          ...results.map((p) => _PlaceTile(
                place: p,
                onTap: () async {
                  await context.store.setPlace(p);
                  if (context.mounted) context.pop();
                },
              )),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: TextButton.icon(
              onPressed: () => context.push(Routes.address),
              icon: const Icon(Icons.add_rounded, color: AppColors.primary),
              label: Text(context.t('svc_loc_add'),
                  style: AppText.title.copyWith(color: AppColors.primary)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _detect() async {
    setState(() => _detecting = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    await context.store.setPlace(MockData.defaultPlace);
    if (!mounted) return;
    setState(() => _detecting = false);
    showToast(context, MockData.defaultPlace.name, icon: Icons.place_rounded);
    context.pop();
  }
}

class _PlaceTile extends StatelessWidget {
  const _PlaceTile({required this.place, required this.onTap});
  final LocationPlace place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selected = context.watchStore.place.name == place.name;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            children: [
              Icon(Icons.location_on_outlined,
                  color: selected ? AppColors.primary : AppColors.inkTertiary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.name, style: AppText.title),
                    Text(place.region, style: AppText.supporting),
                  ],
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
