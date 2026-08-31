import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_card.dart';
import '../widgets/app_screen.dart';
import '../widgets/feedback.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _topics = [
    ('help_my_bookings', Icons.event_note_rounded),
    ('help_payments', Icons.payments_rounded),
    ('help_service_issue', Icons.build_rounded),
    ('help_refund', Icons.currency_rupee_rounded),
    ('help_warranty', Icons.shield_rounded),
    ('help_account', Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: context.t('help_title'),
      subtitle: context.t('help_sub'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.7,
            children: [
              for (final (key, icon) in _topics)
                AppCard(
                  onTap: () {
                    if (key == 'help_service_issue') {
                      context.push(Routes.reportIssue);
                    } else {
                      showToast(context, context.t(key));
                    }
                  },
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: AppColors.primary, size: 24),
                      const SizedBox(height: 8),
                      Text(context.t(key), style: AppText.title,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          _contact(context, Icons.call_rounded, context.t('help_call'), AppColors.success),
          const SizedBox(height: 10),
          _contact(context, Icons.chat_rounded, context.t('help_chat'), AppColors.primary),
          const SizedBox(height: 10),
          _contact(context, Icons.forum_rounded, context.t('help_whatsapp'), const Color(0xFF16A34A)),
        ],
      ),
    );
  }

  Widget _contact(BuildContext context, IconData icon, String label, Color color) {
    return AppCard(
      onTap: () => showToast(context, label, icon: icon),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppText.title)),
          const Icon(Icons.chevron_right_rounded, color: AppColors.inkQuaternary),
        ],
      ),
    );
  }
}
