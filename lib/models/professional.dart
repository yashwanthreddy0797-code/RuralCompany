import 'package:flutter/foundation.dart';

import 'review.dart';

@immutable
class Professional {
  const Professional({
    required this.id,
    required this.name,
    required this.categoryIds,
    required this.rating,
    required this.reviewCount,
    required this.jobsCompleted,
    required this.yearsExperience,
    required this.distanceKm,
    required this.arrivalDayKey,
    required this.arrivalSlot,
    required this.avatarColor,
    required this.bio,
    required this.areasServed,
    required this.languageCodes,
    required this.skills,
    required this.reviews,
    this.identityVerified = true,
    this.skillVerified = true,
    this.backgroundChecked = true,
  });

  final String id;
  final String name;
  final List<String> categoryIds;
  final double rating;
  final int reviewCount;
  final int jobsCompleted;
  final int yearsExperience;
  final double distanceKm;

  /// Translation key for the arrival day ('today' / 'tomorrow').
  final String arrivalDayKey;

  /// Arrival time window, e.g. "2–4 PM" (numerals need no translation).
  final String arrivalSlot;

  /// Seed color for the generated avatar.
  final int avatarColor;

  final String bio;
  final List<String> areasServed;
  final List<String> languageCodes;
  final List<String> skills;
  final List<Review> reviews;

  final bool identityVerified;
  final bool skillVerified;
  final bool backgroundChecked;

  /// Initials for the avatar fallback.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final p = parts.first;
      return (p.length >= 2 ? p.substring(0, 2) : p).toUpperCase();
    }
    return (parts.first[0] + parts[1][0]).toUpperCase();
  }
}
