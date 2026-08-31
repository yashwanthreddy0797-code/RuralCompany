import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/address.dart';
import '../screens/account_screen.dart';
import '../screens/activity_screen.dart';
import '../screens/additional_charge_screen.dart';
import '../screens/address_form_screen.dart';
import '../screens/address_list_screen.dart';
import '../screens/all_services_screen.dart';
import '../screens/booking_confirmed_screen.dart';
import '../screens/booking_detail_screen.dart';
import '../screens/booking_summary_screen.dart';
import '../screens/bookings_screen.dart';
import '../screens/category_detail_screen.dart';
import '../screens/date_time_screen.dart';
import '../screens/help_support_screen.dart';
import '../screens/home_screen.dart';
import '../screens/language_screen.dart';
import '../screens/location_screen.dart';
import '../screens/main_shell.dart';
import '../screens/not_sure_screen.dart';
import '../screens/payment_processing_screen.dart';
import '../screens/payment_screen.dart';
import '../screens/problem_description_screen.dart';
import '../screens/professional_profile_screen.dart';
import '../screens/professionals_screen.dart';
import '../screens/rating_screen.dart';
import '../screens/report_issue_screen.dart';
import '../screens/reschedule_screen.dart';
import '../screens/search_screen.dart';
import '../screens/service_completed_screen.dart';
import '../screens/service_detail_screen.dart';
import '../screens/service_in_progress_screen.dart';
import '../screens/service_location_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/tracking_screen.dart';
import 'routes.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

/// Transform-only slide transition for pushed routes.
///
/// We deliberately avoid a [FadeTransition] here: on Flutter web (CanvasKit) an
/// opacity save-layer can raster-cache the first frame of a route *before* its
/// text glyphs are rasterized, leaving the body blank until the next repaint.
/// A pure transform slide has no such save-layer, so text paints reliably.
CustomTransitionPage<T> _page<T>(Widget child, GoRouterState state) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 240),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return SlideTransition(
        position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(curved),
        child: child,
      );
    },
  );
}

GoRoute _route(String path, Widget Function(GoRouterState) builder) {
  return GoRoute(
    path: path,
    pageBuilder: (context, state) => _page(builder(state), state),
  );
}

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: Routes.splash,
  routes: [
    GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),

    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          navigatorKey: _shellKey,
          routes: [GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: Routes.bookings, builder: (_, _) => const BookingsScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: Routes.activity, builder: (_, _) => const ActivityScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: Routes.account, builder: (_, _) => const AccountScreen())],
        ),
      ],
    ),

    _route(Routes.location, (_) => const LocationScreen()),
    _route(Routes.address, (_) => const AddressListScreen()),
    _route(Routes.addressForm,
        (s) => AddressFormScreen(existing: s.extra as Address?)),
    _route(Routes.services, (_) => const AllServicesScreen()),
    _route(Routes.search, (_) => const SearchScreen()),
    _route(Routes.notSure, (_) => const NotSureScreen()),
    _route(Routes.language, (_) => const LanguageScreen()),
    _route(Routes.help, (_) => const HelpSupportScreen()),

    _route('/category/:id',
        (s) => CategoryDetailScreen(categoryId: s.pathParameters['id']!)),
    _route('/service/:id',
        (s) => ServiceDetailScreen(serviceId: s.pathParameters['id']!)),
    _route('/pro/:id',
        (s) => ProfessionalProfileScreen(
              professionalId: s.pathParameters['id']!,
              inFlow: s.extra == true,
            )),

    _route(Routes.problem, (_) => const ProblemDescriptionScreen()),
    _route(Routes.serviceLocation, (_) => const ServiceLocationScreen()),
    _route(Routes.dateTime, (_) => const DateTimeScreen()),
    _route(Routes.professionals, (_) => const ProfessionalsScreen()),
    _route(Routes.summary, (_) => const BookingSummaryScreen()),
    _route(Routes.payment, (_) => const PaymentScreen()),
    _route(Routes.processing,
        (s) => PaymentProcessingScreen(forceFail: s.extra == true)),
    _route(Routes.confirmed,
        (s) => BookingConfirmedScreen(bookingId: s.extra as String)),

    _route('/track/:id', (s) => TrackingScreen(bookingId: s.pathParameters['id']!)),
    _route('/progress/:id',
        (s) => ServiceInProgressScreen(bookingId: s.pathParameters['id']!)),
    _route('/charge/:id',
        (s) => AdditionalChargeScreen(bookingId: s.pathParameters['id']!)),
    _route('/completed/:id',
        (s) => ServiceCompletedScreen(bookingId: s.pathParameters['id']!)),
    _route('/rating/:id', (s) => RatingScreen(bookingId: s.pathParameters['id']!)),
    _route('/booking-detail/:id',
        (s) => BookingDetailScreen(bookingId: s.pathParameters['id']!)),
    _route('/reschedule/:id',
        (s) => RescheduleScreen(bookingId: s.pathParameters['id']!)),
    _route(Routes.reportIssue,
        (s) => ReportIssueScreen(bookingId: s.extra as String?)),
  ],
);
