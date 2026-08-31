import 'package:flutter/foundation.dart';

import 'enums.dart';

/// A selectable place used for the service-location header and search.
@immutable
class LocationPlace {
  const LocationPlace({
    required this.name,
    required this.region,
    required this.tier,
  });

  final String name;
  final String region;
  final ServiceTier tier;
}
