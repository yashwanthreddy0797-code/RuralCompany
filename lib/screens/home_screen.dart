import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/mock_data.dart';
import '../models/service.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../util/format.dart';
import '../widgets/app_card.dart';
import '../widgets/content_cards.dart';
import '../widgets/pro_avatar.dart';
import '../widgets/rating_stars.dart';
import '../widgets/section_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final categories = MockData.homeCategoryIds
        .map((id) => store.services.categoryById(id))
        .whereType<ServiceCategory>();
    final popular = store.services.popular();
    final pros = store.professionals.all();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async => await Future<void>.delayed(
              const Duration(milliseconds: 600)),
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(child: _Header()),
              SliverToBoxAdapter(child: _SearchBar()),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),

              // Categories
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(
                    title: context.t('home_categories'),
                    actionLabel: context.t('see_all'),
                    onAction: () => context.push(Routes.services),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 96,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      for (final c in categories)
                        Padding(
                          padding: const EdgeInsets.only(right: 14),
                          child: CategoryIconTile(
                            icon: c.icon,
                            label: context.t(c.nameKey),
                            onTap: () => context.push(Routes.category(c.id)),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: CategoryIconTile(
                          icon: Icons.grid_view_rounded,
                          label: context.t('cat_more'),
                          onTap: () => context.push(Routes.services),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
              SliverToBoxAdapter(child: _TellUsCard()),

              // Popular
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(title: context.t('home_popular')),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 148,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
                    physics: const BouncingScrollPhysics(),
                    itemCount: popular.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, i) {
                      final s = popular[i];
                      return PopularServiceCard(
                        service: s,
                        priceLabel: servicePriceLabel(s, context.tr),
                        onTap: () => context.push(Routes.service(s.id)),
                      );
                    },
                  ),
                ),
              ),

              // Trusted professionals
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(title: context.t('home_trusted')),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 168,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
                    physics: const BouncingScrollPhysics(),
                    itemCount: pros.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => _TrustedProCard(index: i),
                  ),
                ),
              ),

              // Nearby / recommended
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(title: context.t('home_nearby')),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
                sliver: SliverList.separated(
                  itemCount: 3,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _NearbyProRow(index: i),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
              SliverToBoxAdapter(child: _PromoBanner()),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.huge)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final place = context.watchStore.place;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH, AppSpacing.md, AppSpacing.screenH, AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push(Routes.location),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.t('home_service_location'),
                      style: AppText.caption.copyWith(letterSpacing: 0.4)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.place_rounded,
                          size: 18, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text('${place.name}, ${place.region}',
                            style: AppText.h3,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                          size: 20, color: AppColors.ink),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _CircleIconButton(
            icon: Icons.translate_rounded,
            onTap: () => context.push(Routes.language),
          ),
          const SizedBox(width: 8),
          Stack(
            clipBehavior: Clip.none,
            children: [
              _CircleIconButton(
                icon: Icons.notifications_none_rounded,
                onTap: () => context.go(Routes.activity),
              ),
              if (context.watchStore.unreadNotifications > 0)
                const Positioned(
                  right: 8,
                  top: 8,
                  child: CircleAvatar(radius: 4, backgroundColor: AppColors.error),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 22, color: AppColors.ink),
        ),
      ),
    );
  }
}

class _SearchBar extends StatefulWidget {
  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  static const _hints = ['Electrician', 'Plumber', 'AC repair', 'Motor repair'];
  int _i = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) setState(() => _i = (_i + 1) % _hints.length);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: GestureDetector(
        onTap: () => context.push(Routes.search),
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.sm,
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: AppColors.inkTertiary),
              const SizedBox(width: 10),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: Text(
                    context.t('home_search_hint'),
                    key: ValueKey(_i),
                    style: AppText.body.copyWith(color: AppColors.inkTertiary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.tune_rounded, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TellUsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: GestureDetector(
        onTap: () => context.push(Routes.notSure),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.primaryDark],
            ),
            boxShadow: AppShadows.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('home_tell_us_title'),
                        style: AppText.h2.copyWith(color: Colors.white)),
                    const SizedBox(height: 8),
                    Text(context.t('home_tell_us_sub'),
                        style: AppText.body.copyWith(
                            color: Colors.white.withValues(alpha: 0.9))),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(context.t('get_started'),
                              style: AppText.button.copyWith(color: AppColors.primary)),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_rounded,
                              size: 18, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.support_agent_rounded,
                    color: Colors.white, size: 34),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustedProCard extends StatelessWidget {
  const _TrustedProCard({required this.index});
  final int index;
  @override
  Widget build(BuildContext context) {
    final pros = context.watchStore.professionals.all();
    final p = pros[index % pros.length];
    final catName = context.t(
        context.watchStore.services.categoryById(p.categoryIds.first)?.nameKey ?? '');
    return SizedBox(
      width: 190,
      child: AppCard(
        onTap: () => context.push(Routes.professional(p.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ProAvatar(professional: p, size: 44),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(p.name,
                                style: AppText.title,
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.verified_rounded,
                              size: 15, color: AppColors.verified),
                        ],
                      ),
                      Text(catName, style: AppText.caption,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            RatingLabel(rating: p.rating, reviewCount: p.reviewCount),
            const SizedBox(height: 6),
            Text('${p.jobsCompleted} ${context.t('jobs')}', style: AppText.caption),
          ],
        ),
      ),
    );
  }
}

class _NearbyProRow extends StatelessWidget {
  const _NearbyProRow({required this.index});
  final int index;
  @override
  Widget build(BuildContext context) {
    final pros = context.watchStore.professionals.all();
    final p = pros[(index + 2) % pros.length];
    final catName = context.t(
        context.watchStore.services.categoryById(p.categoryIds.first)?.nameKey ?? '');
    return AppCard(
      onTap: () => context.push(Routes.professional(p.id)),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ProAvatar(professional: p, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(p.name, style: AppText.title,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.verified_rounded, size: 15, color: AppColors.verified),
                  ],
                ),
                const SizedBox(height: 2),
                Text(catName, style: AppText.caption),
                const SizedBox(height: 4),
                RatingLabel(rating: p.rating, reviewCount: p.reviewCount),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${p.distanceKm.toStringAsFixed(1)} ${context.t('km_away')}',
                  style: AppText.caption),
              const SizedBox(height: 6),
              const Icon(Icons.chevron_right_rounded, color: AppColors.inkQuaternary),
            ],
          ),
        ],
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            const Icon(Icons.workspace_premium_rounded,
                color: AppColors.primary, size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.t('home_promo_title'),
                      style: AppText.title.copyWith(color: AppColors.primaryDark)),
                  const SizedBox(height: 4),
                  Text(context.t('home_promo_sub'),
                      style: AppText.supporting.copyWith(color: AppColors.primaryDark)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
