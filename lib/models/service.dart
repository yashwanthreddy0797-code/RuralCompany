import 'package:flutter/material.dart';

import 'enums.dart';

/// A top-level service category (Electrician, Plumbing, ...).
@immutable
class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.nameKey,
    required this.subtitleKey,
    required this.icon,
    required this.section,
  });

  final String id;
  final String nameKey;
  final String subtitleKey;
  final IconData icon;

  /// Which "All services" section this belongs to.
  final String section;
}

/// A bookable service within a category.
@immutable
class Service {
  const Service({
    required this.id,
    required this.categoryId,
    required this.nameKey,
    required this.descriptionKey,
    required this.pricingType,
    required this.basePrice,
    required this.icon,
    this.durationKey = 'duration_value',
    this.popular = false,
  });

  final String id;
  final String categoryId;
  final String nameKey;
  final String descriptionKey;
  final PricingType pricingType;

  /// Base price in whole rupees. For [PricingType.inspection] this is the
  /// inspection fee.
  final int basePrice;
  final IconData icon;
  final String durationKey;
  final bool popular;
}
