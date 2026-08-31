import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_screen.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/feedback.dart';
import '../widgets/primary_button.dart';
import '../widgets/selectable_chip.dart';
import 'problem_voice_sheet.dart';

class ProblemDescriptionScreen extends StatefulWidget {
  const ProblemDescriptionScreen({super.key});

  @override
  State<ProblemDescriptionScreen> createState() =>
      _ProblemDescriptionScreenState();
}

class _ProblemDescriptionScreenState extends State<ProblemDescriptionScreen> {
  final _controller = TextEditingController();

  static const _problems = [
    ('problem_not_working', Icons.power_off_rounded),
    ('problem_making_noise', Icons.graphic_eq_rounded),
    ('problem_sparking', Icons.flash_on_rounded),
    ('problem_slow', Icons.speed_rounded),
    ('problem_leaking', Icons.water_drop_rounded),
    ('problem_installation', Icons.handyman_rounded),
    ('problem_general_service', Icons.build_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _controller.text = context.store.draft?.problemText ?? '';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = context.watchStore.draft;
    if (draft == null) return _noDraft(context);

    return AppScreen(
      title: context.t('problem_title'),
      subtitle: context.t('problem_sub'),
      bottomBar: BottomCtaBar(
        child: PrimaryButton(
          label: context.t('continue'),
          onPressed: () {
            context.store.updateDraft((d) => d.problemText = _controller.text.trim());
            context.push(Routes.serviceLocation);
          },
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.t('problem_select'), style: AppText.label),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (key, icon) in _problems)
                SelectableChip(
                  label: context.t(key),
                  icon: icon,
                  selected: draft.problemKeys.contains(key),
                  onTap: () => context.store.updateDraft((d) {
                    if (!d.problemKeys.remove(key)) d.problemKeys.add(key);
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // Text description
          Text(context.t('problem_describe'), style: AppText.label),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  maxLines: 3,
                  style: AppText.body.copyWith(color: AppColors.ink),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(12),
                    hintText: context.t('problem_describe_hint'),
                    hintStyle: AppText.body.copyWith(color: AppColors.inkQuaternary),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _startVoice,
                    icon: const Icon(Icons.mic_rounded, size: 20),
                    label: Text(context.t('problem_voice')),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          // Photos
          Row(
            children: [
              Text(context.t('problem_add_photos'), style: AppText.label),
              const SizedBox(width: 8),
              Text('(${context.t('optional')})', style: AppText.caption),
            ],
          ),
          const SizedBox(height: 6),
          Text(context.t('problem_photos_help'), style: AppText.supporting),
          const SizedBox(height: 12),
          _PhotoRow(
            count: draft.photoCount,
            onAdd: _addPhoto,
            onRemove: (i) => context.store.updateDraft((d) => d.photoCount -= 1),
          ),
        ],
      ),
    );
  }

  Widget _noDraft(BuildContext context) => AppScreen(
        title: context.t('problem_title'),
        child: const SizedBox.shrink(),
      );

  Future<void> _startVoice() async {
    final captured = await showProblemVoiceSheet(context);
    if (captured == true && mounted) {
      final note = context.tr('problem_voice_captured');
      _controller.text = _controller.text.isEmpty ? note : '${_controller.text}\n$note';
      setState(() {});
    }
  }

  void _addPhoto() {
    final draft = context.store.draft;
    if (draft == null || draft.photoCount >= 5) return;
    showAppSheet<void>(context, builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenH, AppSpacing.md, AppSpacing.screenH, AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _sourceButton(ctx, Icons.photo_camera_rounded,
                      context.t('photos_camera')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _sourceButton(ctx, Icons.photo_library_rounded,
                      context.t('photos_gallery')),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _sourceButton(BuildContext ctx, IconData icon, String label) {
    return GestureDetector(
      onTap: () {
        context.store.updateDraft((d) => d.photoCount += 1);
        Navigator.of(ctx).pop();
        showToast(context, context.tr('toast_added_photo'),
            icon: Icons.check_circle_rounded);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: AppColors.surfaceSunken,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, size: 34, color: AppColors.primary),
            const SizedBox(height: 10),
            Text(label, style: AppText.title),
          ],
        ),
      ),
    );
  }
}

class _PhotoRow extends StatelessWidget {
  const _PhotoRow({required this.count, required this.onAdd, required this.onRemove});
  final int count;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  static const _tints = [
    Color(0xFFDDE3FF), Color(0xFFDCF3EE), Color(0xFFFDE7D6),
    Color(0xFFE9DEFB), Color(0xFFFAD9D6),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (var i = 0; i < count; i++)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Stack(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: _tints[i % _tints.length],
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.image_rounded,
                        color: AppColors.inkTertiary, size: 28),
                  ),
                  Positioned(
                    right: 4,
                    top: 4,
                    child: GestureDetector(
                      onTap: () => onRemove(i),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                            color: AppColors.ink, shape: BoxShape.circle),
                        child: const Icon(Icons.close_rounded,
                            size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (count < 5)
            GestureDetector(
              onTap: onAdd,
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppColors.borderStrong,
                      style: BorderStyle.solid),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_rounded, color: AppColors.primary),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
