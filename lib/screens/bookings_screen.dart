import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/booking.dart';
import '../models/enums.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../util/format.dart';
import '../widgets/app_card.dart';
import '../widgets/badges.dart';
import '../widgets/pro_avatar.dart';
import '../widgets/states.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 3, vsync: this);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore;
    final upcoming = store.bookingsByStatus(
        {BookingStatus.confirmed, BookingStatus.onTheWay, BookingStatus.inProgress});
    final completed = store.bookingsByStatus({BookingStatus.completed});
    final cancelled = store.bookingsByStatus({BookingStatus.cancelled});

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: AppSpacing.screenH,
        title: Text(context.t('bookings_title'), style: AppText.h2),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TabBar(
              controller: _tab,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.inkTertiary,
              indicatorColor: AppColors.primary,
              indicatorSize: TabBarIndicatorSize.label,
              labelStyle: AppText.title,
              tabs: [
                Tab(text: context.t('bookings_upcoming')),
                Tab(text: context.t('bookings_completed')),
                Tab(text: context.t('bookings_cancelled')),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _list(upcoming, 'bookings_empty_upcoming'),
          _list(completed, 'bookings_empty_completed'),
          _list(cancelled, 'bookings_empty_cancelled'),
        ],
      ),
    );
  }

  Widget _list(List<Booking> items, String emptyKey) {
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.event_note_rounded,
        title: context.t(emptyKey),
        message: context.t('bookings_empty_sub'),
        ctaLabel: context.t('bookings_empty_cta'),
        onCta: () => context.go(Routes.home),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.screenH),
      physics: const BouncingScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) => BookingCard(booking: items[i]),
    );
  }
}

class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final when = b.isAsap
        ? context.t('asap')
        : '${b.date != null ? formatShortDate(b.date!) : context.t('today')}${b.timeSlot.isNotEmpty ? ', ${b.timeSlot}' : ''}';
    return AppCard(
      onTap: () => context.push(Routes.bookingDetail(b.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.surfaceSunken,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(b.service.icon, color: AppColors.primary, size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t(b.service.nameKey),
                        style: AppText.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(when, style: AppText.supporting),
                  ],
                ),
              ),
              StatusBadge(status: b.status, label: context.t(b.status.labelKey)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              if (b.professional != null) ...[
                ProAvatar(professional: b.professional!, size: 28),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(b.professional!.name,
                      style: AppText.supporting.copyWith(
                          color: AppColors.ink, fontWeight: FontWeight.w600),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ] else
                const Spacer(),
              Text(rupees(b.price.total),
                  style: AppText.h3.copyWith(color: AppColors.primaryDark)),
            ],
          ),
        ],
      ),
    );
  }
}

String formatShortDate(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  return '${d.day} ${months[d.month - 1]}';
}
