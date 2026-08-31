import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/feedback.dart';

/// Opens the mock voice-capture sheet. Returns true when a note is "captured".
Future<bool?> showProblemVoiceSheet(BuildContext context) {
  return showAppSheet<bool>(context, builder: (_) => const _VoiceSheet());
}

class _VoiceSheet extends StatefulWidget {
  const _VoiceSheet();

  @override
  State<_VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends State<_VoiceSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
        ..repeat(reverse: true);
  bool _listening = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _listening = false);
      _pulse.stop();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH, AppSpacing.lg, AppSpacing.screenH, AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle(),
          const SizedBox(height: AppSpacing.xl),
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, child) {
              final scale = _listening ? 1 + _pulse.value * 0.15 : 1.0;
              return Transform.scale(scale: scale, child: child);
            },
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: _listening ? AppColors.primary : AppColors.success,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (_listening ? AppColors.primary : AppColors.success)
                        .withValues(alpha: 0.3),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Icon(_listening ? Icons.mic_rounded : Icons.check_rounded,
                  color: Colors.white, size: 44),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            _listening
                ? context.t('problem_voice_listening')
                : context.t('problem_voice_captured'),
            style: AppText.h3,
          ),
          const SizedBox(height: 6),
          Text(context.t('problem_voice_hint'),
              style: AppText.supporting, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xl),
          if (!_listening)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => context.pop(true),
                child: Text(context.t('done'), style: AppText.button),
              ),
            ),
        ],
      ),
    );
  }
}
