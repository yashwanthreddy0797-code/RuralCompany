import 'dart:math';

import '../models/app_notification.dart';
import '../models/booking.dart';
import '../models/enums.dart';
import '../models/professional.dart';
import '../models/service.dart';
import 'mock_data.dart';

/// Repositories abstract the data source. Today they return mock data; each can
/// later be replaced with an API-backed implementation without touching the UI.

class ServiceRepository {
  const ServiceRepository();

  List<ServiceCategory> categories() => MockData.categories;

  ServiceCategory? categoryById(String id) {
    for (final c in MockData.categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<Service> all() => MockData.services;

  List<Service> forCategory(String categoryId) =>
      MockData.services.where((s) => s.categoryId == categoryId).toList();

  Service? byId(String id) {
    for (final s in MockData.services) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<Service> popular() => MockData.popularServiceIds
      .map(byId)
      .whereType<Service>()
      .toList(growable: false);

  /// Searches by resolved (translated) name using [tr].
  List<Service> search(String query, String Function(String) tr) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return MockData.services.where((s) {
      final name = tr(s.nameKey).toLowerCase();
      final cat = tr(categoryById(s.categoryId)?.nameKey ?? '').toLowerCase();
      return name.contains(q) || cat.contains(q);
    }).toList();
  }

  /// Very small heuristic "AI" categorizer for the "not sure" flow.
  Service? suggestFromText(String text) {
    final t = text.toLowerCase();
    final rules = <List<String>, String>{
      ['fan', 'ceiling']: 'fan_repair',
      ['motor', 'bore', 'pump', 'borewell']: 'motor_inspection',
      ['bike', 'scooter', 'two wheeler', 'won\'t start', 'wont start']:
          'bike_service',
      ['car']: 'car_service',
      ['leak', 'water', 'tap', 'pipe', 'drip']: 'leak_repair',
      ['ac', 'cooling', 'air condition']: 'ac_service',
      ['fridge', 'refrigerator']: 'fridge_repair',
      ['washing', 'washer']: 'washing_machine',
      ['light', 'switch', 'socket', 'power', 'current', 'shock', 'spark']:
          'power_issue',
      ['tractor']: 'tractor_repair',
      ['paint']: 'wall_painting',
      ['door', 'furniture', 'wood']: 'furniture_repair',
    };
    for (final entry in rules.entries) {
      if (entry.key.any(t.contains)) return byId(entry.value);
    }
    return byId('electrical_inspection');
  }
}

class ProfessionalRepository {
  const ProfessionalRepository();

  List<Professional> all() => MockData.professionals;

  Professional? byId(String id) {
    for (final p in MockData.professionals) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Professionals for a service's category, falling back to all so the
  /// marketplace is never empty in the demo.
  List<Professional> forService(Service service) {
    final matches = MockData.professionals
        .where((p) => p.categoryIds.contains(service.categoryId))
        .toList();
    return matches.isNotEmpty ? matches : MockData.professionals;
  }
}

class NotificationRepository {
  const NotificationRepository();

  List<AppNotification> all() => MockData.notifications;
}

class PaymentRepository {
  const PaymentRepository();

  /// Simulates payment processing. Returns success unless [forceFail].
  Future<bool> process(PaymentMethodType method, {bool forceFail = false}) async {
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    return !forceFail;
  }
}

class BookingRepository {
  const BookingRepository();

  String newBookingId() {
    final n = 100000 + _idRandom.nextInt(900000);
    return 'RSN-$n';
  }

  /// Seed history so the Bookings tab and rebook flows have content on first
  /// run. Uses the other repositories to resolve services/professionals.
  List<Booking> seedHistory(
    ServiceRepository services,
    ProfessionalRepository pros,
  ) {
    final acService = services.byId('ac_service')!;
    final suresh = pros.byId('suresh')!;
    final tap = services.byId('tap_repair')!;
    final imran = pros.byId('imran')!;

    return [
      Booking(
        id: 'RSN-480912',
        service: acService,
        professional: suresh,
        problemKeys: const ['problem_general_service'],
        timeSlot: '12–2 PM',
        date: DateTime.now().subtract(const Duration(days: 19)),
        price: const PriceBreakdown(
          serviceFee: 499,
          platformFee: 39,
          travelFee: 49,
          taxes: 30,
          partsApproved: 82,
        ),
        paymentMethod: PaymentMethodType.upi,
        paymentStatus: PaymentStatus.success,
        status: BookingStatus.completed,
        rating: 5,
        reviewTags: const ['rating_tag_on_time', 'rating_tag_quality'],
      ),
      Booking(
        id: 'RSN-472183',
        service: tap,
        professional: imran,
        problemKeys: const ['problem_leaking'],
        timeSlot: '4–6 PM',
        date: DateTime.now().subtract(const Duration(days: 6)),
        price: const PriceBreakdown(
          serviceFee: 199,
          platformFee: 29,
          travelFee: 39,
          taxes: 13,
        ),
        paymentMethod: PaymentMethodType.cash,
        paymentStatus: PaymentStatus.none,
        status: BookingStatus.cancelled,
      ),
    ];
  }
}

final Random _idRandom = Random();
