import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/service.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../util/format.dart';
import '../widgets/app_card.dart';
import '../widgets/app_screen.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/primary_button.dart';
import 'problem_voice_sheet.dart';

class NotSureScreen extends StatefulWidget {
  const NotSureScreen({super.key});

  @override
  State<NotSureScreen> createState() => _NotSureScreenState();
}

class _NotSureScreenState extends State<NotSureScreen> {
  final _controller = TextEditingController();
  Service? _suggestion;

  static const _examples = [
    'notsure_ex1',
    'notsure_ex2',
    'notsure_ex3',
    'notsure_ex4',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _analyze() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _suggestion = context.store.services.suggestFromText(text));
  }

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: context.t('notsure_title'),
      subtitle: context.t('notsure_sub'),
      bottomBar: _suggestion == null
          ? BottomCtaBar(
              child: PrimaryButton(
                label: context.t('notsure_analyze'),
                icon: Icons.auto_awesome_rounded,
                onPressed: _controller.text.trim().isEmpty ? null : _analyze,
              ),
            )
          : BottomCtaBar(
              child: PrimaryButton(
                label: context.t('continue'),
                onPressed: () => context.push(Routes.service(_suggestion!.id)),
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  maxLines: 3,
                  onChanged: (_) => setState(() => _suggestion = null),
                  style: AppText.body.copyWith(color: AppColors.ink),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(12),
                    hintText: context.t('notsure_hint'),
                    hintStyle: AppText.body.copyWith(color: AppColors.inkQuaternary),
                  ),
                ),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: _startVoice,
                      icon: const Icon(Icons.mic_rounded, size: 20),
                      label: Text(context.t('notsure_use_voice')),
                    ),
                    const Spacer(),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(context.t('notsure_examples'), style: AppText.label),
          const SizedBox(height: 12),
          ..._examples.map((k) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ExampleTile(
                  label: context.t(k),
                  onTap: () {
                    _controller.text = context.t(k);
                    _analyze();
                  },
                ),
              )),
          if (_suggestion != null) ...[
            const SizedBox(height: AppSpacing.lg),
            _SuggestionCard(service: _suggestion!),
          ],
        ],
      ),
    );
  }

  Future<void> _startVoice() async {
    final captured = await showProblemVoiceSheet(context);
    if (captured == true && mounted) {
      _controller.text = context.tr('notsure_ex4');
      _analyze();
    }
  }
}

class _ExampleTile extends StatelessWidget {
  const _ExampleTile({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          const Icon(Icons.chat_bubble_outline_rounded,
              size: 18, color: AppColors.inkTertiary),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppText.body.copyWith(color: AppColors.ink))),
          const Icon(Icons.north_east_rounded, size: 16, color: AppColors.inkQuaternary),
        ],
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.service});
  final Service service;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(context.t('notsure_result_title'),
                  style: AppText.title.copyWith(color: AppColors.primaryDark)),
            ],
          ),
          const SizedBox(height: 4),
          Text(context.t('notsure_result_sub'),
              style: AppText.supporting.copyWith(color: AppColors.primaryDark)),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSunken,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(service.icon, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t(service.nameKey), style: AppText.title),
                      const SizedBox(height: 2),
                      Text(servicePriceLabel(service, context.tr),
                          style: AppText.supporting.copyWith(
                              color: AppColors.primaryDark, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
