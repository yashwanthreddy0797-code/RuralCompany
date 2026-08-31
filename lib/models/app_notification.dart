import 'package:flutter/foundation.dart';

import 'enums.dart';

@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.titleKey,
    required this.bodyKey,
    required this.timeAgoKey,
    this.read = false,
  });

  final String id;
  final AppNotificationType type;
  final String titleKey;
  final String bodyKey;
  final String timeAgoKey;
  final bool read;

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        type: type,
        titleKey: titleKey,
        bodyKey: bodyKey,
        timeAgoKey: timeAgoKey,
        read: read ?? this.read,
      );
}
