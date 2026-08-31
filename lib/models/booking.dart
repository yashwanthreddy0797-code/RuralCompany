import 'package:flutter/foundation.dart';

import 'address.dart';
import 'app_location.dart';
import 'enums.dart';
import 'professional.dart';
import 'service.dart';

/// Transparent price breakdown for a booking.
@immutable
class PriceBreakdown {
  const PriceBreakdown({
    required this.serviceFee,
    required this.platformFee,
    required this.travelFee,
    required this.taxes,
    this.partsApproved = 0,
  });

  final int serviceFee;
  final int platformFee;
  final int travelFee;
  final int taxes;
  final int partsApproved;

  int get total => serviceFee + platformFee + travelFee + taxes + partsApproved;

  PriceBreakdown copyWith({int? partsApproved}) => PriceBreakdown(
        serviceFee: serviceFee,
        platformFee: platformFee,
        travelFee: travelFee,
        taxes: taxes,
        partsApproved: partsApproved ?? this.partsApproved,
      );
}

/// A booking. During the flow it acts as a mutable draft; once confirmed it is
/// added to history.
class Booking {
  Booking({
    required this.id,
    required this.service,
    this.professional,
    this.problemKeys = const [],
    this.problemText = '',
    this.photoCount = 0,
    this.address,
    this.place,
    this.date,
    this.timeSlot = '',
    this.isAsap = false,
    required this.price,
    this.paymentMethod,
    this.paymentStatus = PaymentStatus.none,
    this.status = BookingStatus.confirmed,
    DateTime? createdAt,
    this.rating,
    this.reviewTags = const [],
    this.reviewText = '',
    this.warrantyDays = 30,
    this.trackStage = TrackStage.assigned,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  Service service;
  Professional? professional;
  List<String> problemKeys;
  String problemText;
  int photoCount;
  Address? address;
  LocationPlace? place;
  DateTime? date;
  String timeSlot;
  bool isAsap;
  PriceBreakdown price;
  PaymentMethodType? paymentMethod;
  PaymentStatus paymentStatus;
  BookingStatus status;
  final DateTime createdAt;
  double? rating;
  List<String> reviewTags;
  String reviewText;
  int warrantyDays;
  TrackStage trackStage;

  Booking clone() => Booking(
        id: id,
        service: service,
        professional: professional,
        problemKeys: List.of(problemKeys),
        problemText: problemText,
        photoCount: photoCount,
        address: address,
        place: place,
        date: date,
        timeSlot: timeSlot,
        isAsap: isAsap,
        price: price,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus,
        status: status,
        createdAt: createdAt,
        rating: rating,
        reviewTags: List.of(reviewTags),
        reviewText: reviewText,
        warrantyDays: warrantyDays,
        trackStage: trackStage,
      );
}
