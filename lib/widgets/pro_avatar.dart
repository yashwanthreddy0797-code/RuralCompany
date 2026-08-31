import 'package:flutter/material.dart';

import '../models/professional.dart';
import '../theme/app_typography.dart';

/// Generated avatar from the professional's initials + seed color.
class ProAvatar extends StatelessWidget {
  const ProAvatar({super.key, required this.professional, this.size = 52});
  final Professional professional;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Color(professional.avatarColor);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Colors.black, 0.18)!],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        professional.initials,
        style: AppText.h3.copyWith(
          color: Colors.white,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
