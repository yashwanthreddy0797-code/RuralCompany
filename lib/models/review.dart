import 'package:flutter/foundation.dart';

@immutable
class Review {
  const Review({
    required this.author,
    required this.rating,
    required this.timeAgo,
    required this.text,
    this.serviceLabel,
  });

  final String author;
  final double rating;
  final String timeAgo;
  final String text;
  final String? serviceLabel;
}
