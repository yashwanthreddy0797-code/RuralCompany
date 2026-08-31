/// How a service's price is expressed.
enum PricingType { from, fixed, inspection }

/// Operational availability tiers, driven by geography.
enum ServiceTier {
  tier1('available_20_40'),
  tier2('available_today'),
  tier3('available_today_tomorrow'),
  rural('available_scheduled');

  const ServiceTier(this.availabilityKey);
  final String availabilityKey;
}

enum BookingStatus { confirmed, onTheWay, inProgress, completed, cancelled }

extension BookingStatusX on BookingStatus {
  String get labelKey => switch (this) {
        BookingStatus.confirmed => 'status_confirmed',
        BookingStatus.onTheWay => 'status_on_the_way',
        BookingStatus.inProgress => 'status_in_progress',
        BookingStatus.completed => 'status_completed',
        BookingStatus.cancelled => 'status_cancelled',
      };
}

enum PaymentMethodType { upi, card, cash, wallet }

enum PaymentStatus { none, processing, success, failed }

enum SaveAsLabel { home, work, other }

extension SaveAsLabelX on SaveAsLabel {
  String get labelKey => switch (this) {
        SaveAsLabel.home => 'address_home',
        SaveAsLabel.work => 'address_work',
        SaveAsLabel.other => 'address_other',
      };
}

enum AppNotificationType { booking, payment, technician, promo, warranty, reminder }

/// Stages of the live-tracking timeline.
enum TrackStage { confirmed, assigned, onWay, arrived, started, completed }
