import '../models/enums.dart';
import '../models/service.dart';

/// Formats an integer rupee amount as ₹1,23,456 (Indian grouping: the last
/// three digits, then groups of two).
String rupees(int amount) {
  final sign = amount < 0 ? '-' : '';
  final s = amount.abs().toString();
  String out;
  if (s.length <= 3) {
    out = s;
  } else {
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    out = '${parts.join(',')},$last3';
  }
  return '$sign₹$out';
}

/// Short price label for a service card, e.g. "From ₹249" or "Inspection ₹149".
String servicePriceLabel(Service s, String Function(String) tr) {
  switch (s.pricingType) {
    case PricingType.from:
      return '${tr('from')} ${rupees(s.basePrice)}';
    case PricingType.fixed:
      return rupees(s.basePrice);
    case PricingType.inspection:
      return tr('inspection_required');
  }
}
