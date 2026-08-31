import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_data.dart';
import '../data/repositories.dart';
import '../i18n/app_language.dart';
import '../i18n/app_localizations.dart';
import '../models/address.dart';
import '../models/app_location.dart';
import '../models/app_notification.dart';
import '../models/booking.dart';
import '../models/enums.dart';
import '../models/professional.dart';
import '../models/service.dart';
import 'booking_draft.dart';

/// Single source of truth for guest/session state. Provided at the root and
/// consumed via Provider throughout the app.
class AppStore extends ChangeNotifier {
  AppStore({
    this.services = const ServiceRepository(),
    this.professionals = const ProfessionalRepository(),
    this.notificationsRepo = const NotificationRepository(),
    this.payments = const PaymentRepository(),
    this.bookingsRepo = const BookingRepository(),
  });

  final ServiceRepository services;
  final ProfessionalRepository professionals;
  final NotificationRepository notificationsRepo;
  final PaymentRepository payments;
  final BookingRepository bookingsRepo;

  static const _kLang = 'rc_language';
  static const _kPlace = 'rc_place';
  static const _kAddresses = 'rc_addresses';
  static const _kSelectedAddress = 'rc_selected_address';

  SharedPreferences? _prefs;

  // ----- State -----
  AppLanguage _language = AppLanguage.en;
  LocationPlace _place = MockData.defaultPlace;
  final List<Address> _addresses = [];
  String? _selectedAddressId;
  final List<Booking> _bookings = [];
  final List<AppNotification> _notifications = [];
  final List<String> _recentSearches = [];
  final List<String> _savedServiceIds = [];

  BookingDraft? _draft;

  // ----- Getters -----
  AppLanguage get language => _language;
  LocationPlace get place => _place;
  List<Address> get addresses => List.unmodifiable(_addresses);
  List<Booking> get bookings => List.unmodifiable(_bookings);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  List<String> get recentSearches => List.unmodifiable(_recentSearches);
  List<String> get savedServiceIds => List.unmodifiable(_savedServiceIds);
  BookingDraft? get draft => _draft;

  int get unreadNotifications => _notifications.where((n) => !n.read).length;

  Address? get selectedAddress {
    if (_addresses.isEmpty) return null;
    return _addresses.firstWhere(
      (a) => a.id == _selectedAddressId,
      orElse: () => _addresses.first,
    );
  }

  List<Booking> bookingsByStatus(Set<BookingStatus> statuses) =>
      _bookings.where((b) => statuses.contains(b.status)).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Booking? bookingById(String id) {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  // ----- Localization -----
  String t(String key) => translate(_language, key);

  // ----- Init / persistence -----
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    _language = AppLanguage.fromCode(_prefs!.getString(_kLang));

    final placeJson = _prefs!.getString(_kPlace);
    if (placeJson != null) {
      try {
        final m = jsonDecode(placeJson) as Map<String, dynamic>;
        _place = LocationPlace(
          name: m['name'] as String,
          region: m['region'] as String,
          tier: ServiceTier.values
              .firstWhere((t) => t.name == m['tier'], orElse: () => ServiceTier.tier2),
        );
      } catch (_) {}
    }

    final addrList = _prefs!.getStringList(_kAddresses);
    if (addrList != null) {
      for (final s in addrList) {
        try {
          _addresses.add(Address.fromJson(jsonDecode(s) as Map<String, dynamic>));
        } catch (_) {}
      }
    }
    _selectedAddressId = _prefs!.getString(_kSelectedAddress);

    // Seed history + notifications (session data; not persisted).
    _bookings.addAll(bookingsRepo.seedHistory(services, professionals));
    _notifications.addAll(notificationsRepo.all());

    notifyListeners();
  }

  Future<void> _persistPlace() async {
    await _prefs?.setString(
      _kPlace,
      jsonEncode({'name': _place.name, 'region': _place.region, 'tier': _place.tier.name}),
    );
  }

  Future<void> _persistAddresses() async {
    await _prefs?.setStringList(
      _kAddresses,
      _addresses.map((a) => jsonEncode(a.toJson())).toList(),
    );
    if (_selectedAddressId != null) {
      await _prefs?.setString(_kSelectedAddress, _selectedAddressId!);
    }
  }

  // ----- Language -----
  Future<void> setLanguage(AppLanguage lang) async {
    _language = lang;
    await _prefs?.setString(_kLang, lang.code);
    notifyListeners();
  }

  // ----- Location -----
  Future<void> setPlace(LocationPlace place) async {
    _place = place;
    await _persistPlace();
    notifyListeners();
  }

  // ----- Addresses -----
  void addAddress(Address address, {bool select = true}) {
    _addresses.add(address);
    if (select) _selectedAddressId = address.id;
    _persistAddresses();
    notifyListeners();
  }

  void updateAddress(Address address) {
    final i = _addresses.indexWhere((a) => a.id == address.id);
    if (i != -1) _addresses[i] = address;
    _persistAddresses();
    notifyListeners();
  }

  void removeAddress(String id) {
    _addresses.removeWhere((a) => a.id == id);
    if (_selectedAddressId == id) {
      _selectedAddressId = _addresses.isNotEmpty ? _addresses.first.id : null;
    }
    _persistAddresses();
    notifyListeners();
  }

  void selectAddress(String id) {
    _selectedAddressId = id;
    _persistAddresses();
    notifyListeners();
  }

  // ----- Saved services -----
  bool isServiceSaved(String id) => _savedServiceIds.contains(id);

  void toggleSavedService(String id) {
    if (!_savedServiceIds.remove(id)) _savedServiceIds.add(id);
    notifyListeners();
  }

  // ----- Search -----
  void addRecentSearch(String q) {
    final query = q.trim();
    if (query.isEmpty) return;
    _recentSearches.remove(query);
    _recentSearches.insert(0, query);
    if (_recentSearches.length > 6) _recentSearches.removeLast();
    notifyListeners();
  }

  // ----- Notifications -----
  void markAllNotificationsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(read: true);
    }
    notifyListeners();
  }

  // ----- Booking draft flow -----
  BookingDraft startBooking(Service service) {
    final d = BookingDraft(service: service);
    d.address = selectedAddress;
    d.place = _place;
    _draft = d;
    notifyListeners();
    return d;
  }

  void updateDraft(void Function(BookingDraft draft) mutate) {
    if (_draft == null) return;
    mutate(_draft!);
    notifyListeners();
  }

  /// Finalizes the draft into a confirmed booking added to history.
  Booking confirmBooking() {
    final d = _draft!;
    final booking = Booking(
      id: bookingsRepo.newBookingId(),
      service: d.service,
      professional: d.professional,
      problemKeys: List.of(d.problemKeys),
      problemText: d.problemText,
      photoCount: d.photoCount,
      address: d.address,
      place: d.place,
      date: d.isAsap ? DateTime.now() : d.date,
      timeSlot: d.isAsap ? '' : d.timeSlot,
      isAsap: d.isAsap,
      price: d.price,
      paymentMethod: d.paymentMethod,
      paymentStatus: d.paymentMethod == PaymentMethodType.cash
          ? PaymentStatus.none
          : PaymentStatus.success,
      status: BookingStatus.confirmed,
      trackStage: TrackStage.assigned,
    );
    _bookings.insert(0, booking);
    notifyListeners();
    return booking;
  }

  void clearDraft() {
    _draft = null;
  }

  /// Pre-fills a draft from a past booking (rebook).
  BookingDraft rebookFrom(Booking booking) {
    final d = BookingDraft(service: booking.service);
    d.professional = booking.professional;
    d.problemKeys = List.of(booking.problemKeys);
    d.address = booking.address ?? selectedAddress;
    d.place = booking.place ?? _place;
    _draft = d;
    notifyListeners();
    return d;
  }

  // ----- Booking lifecycle (tracking / progress) -----
  void setTrackStage(String bookingId, TrackStage stage) {
    final b = bookingById(bookingId);
    if (b == null) return;
    b.trackStage = stage;
    b.status = switch (stage) {
      TrackStage.confirmed || TrackStage.assigned => BookingStatus.confirmed,
      TrackStage.onWay || TrackStage.arrived => BookingStatus.onTheWay,
      TrackStage.started => BookingStatus.inProgress,
      TrackStage.completed => BookingStatus.completed,
    };
    notifyListeners();
  }

  void approveAdditionalCharge(String bookingId, int amount) {
    final b = bookingById(bookingId);
    if (b == null) return;
    b.price = b.price.copyWith(partsApproved: b.price.partsApproved + amount);
    notifyListeners();
  }

  void completeBooking(String bookingId) {
    final b = bookingById(bookingId);
    if (b == null) return;
    b.status = BookingStatus.completed;
    b.trackStage = TrackStage.completed;
    notifyListeners();
  }

  void submitReview(String bookingId, double rating, List<String> tags, String text) {
    final b = bookingById(bookingId);
    if (b == null) return;
    b.rating = rating;
    b.reviewTags = tags;
    b.reviewText = text;
    notifyListeners();
  }

  void rescheduleBooking(String bookingId, DateTime? date, String timeSlot) {
    final b = bookingById(bookingId);
    if (b == null) return;
    b.date = date;
    b.timeSlot = timeSlot;
    b.isAsap = false;
    notifyListeners();
  }

  void cancelBooking(String bookingId) {
    final b = bookingById(bookingId);
    if (b == null) return;
    b.status = BookingStatus.cancelled;
    notifyListeners();
  }

  // ----- Convenience passthroughs -----
  List<ServiceCategory> get categories => services.categories();
  List<Professional> professionalsForService(Service s) =>
      professionals.forService(s);
}
