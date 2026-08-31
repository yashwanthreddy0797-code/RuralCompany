import '../models/address.dart';
import '../models/app_location.dart';
import '../models/booking.dart';
import '../models/enums.dart';
import '../models/professional.dart';
import '../models/service.dart';

/// Mutable in-flight booking being assembled across the flow screens.
class BookingDraft {
  BookingDraft({required this.service});

  Service service;
  List<String> problemKeys = [];
  String problemText = '';
  int photoCount = 0;
  Address? address;
  LocationPlace? place;
  DateTime? date;
  String timeSlot = '';
  bool isAsap = false;
  Professional? professional;
  PaymentMethodType? paymentMethod;

  /// Transparent pricing derived from the selected service.
  PriceBreakdown get price {
    final serviceFee = service.basePrice;
    final platformFee = 29;
    final travelFee = switch (place?.tier ?? ServiceTier.tier2) {
      ServiceTier.tier1 => 39,
      ServiceTier.tier2 => 49,
      ServiceTier.tier3 => 59,
      ServiceTier.rural => 69,
    };
    final taxes = ((serviceFee + platformFee + travelFee) * 0.05).round();
    return PriceBreakdown(
      serviceFee: serviceFee,
      platformFee: platformFee,
      travelFee: travelFee,
      taxes: taxes,
    );
  }
}
