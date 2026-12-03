import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/design_system/tokens/radii.dart';
import '../../../../core/di/injection.dart';
import '../../../backup/domain/services/backup_reminder_service.dart';
import '../../../backup/presentation/widgets/last_backup_label.dart';
import '../../../transactions/presentation/bloc/transaction_bloc.dart';

/// «از اطلاعاتت پشتیبان بگیر» on the home screen, once there's data to lose
/// and the last backup is a week old (or never happened). «بعداً» hides it
/// for a few days.
class BackupNudge extends StatelessWidget {
  const BackupNudge({super.key});

  @override
  Widget build(BuildContext context) {
    if (!sl.isRegistered<BackupReminderService>()) {
      return const SizedBox.shrink();
    }
    final reminder = sl<BackupReminderService>();
    final count = switch (context.watch<TransactionBloc>().state) {
      final TransactionLoaded s => s.transactions.length,
      _ => 0,
    };

    return ListenableBuilder(
      listenable: Listenable.merge([
        reminder.lastBackup,
        reminder.snoozedUntil,
      ]),
      builder: (context, _) {
        if (!reminder.shouldRemind(transactionCount: count)) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: _Card(
            last: reminder.lastBackup.value,
            onBackup: () => context.push('/backup'),
            onLater: reminder.snooze,
          ),
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  final DateTime? last;
  final VoidCallback onBackup;
  final VoidCallback onLater;

  const _Card({
    required this.last,
    required this.onBackup,
    required this.onLater,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.customColors;
    final isPersian = context.l10n.isPersian;
    final tone = colors.warning;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      key: const Key('backup-nudge'),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(KifinoRadii.md),
        border: Border.all(color: tone.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.shield_outlined, color: tone, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPersian
                          ? 'از اطلاعاتت پشتیبان بگیر'
                          : 'Back up your data',
                      style: AppTypography.titleSmall.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isPersian
                          ? '${lastBackupLabel(last)}. همه چیز فقط روی همین '
                                'گوشی است؛ اگر گوشی خراب یا گم شود، اطلاعات '
                                'برنمی‌گردد.'
                          : 'Everything lives only on this phone. Without a '
                                'backup file, a lost phone means lost records.',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: onLater,
                child: Text(isPersian ? 'بعداً' : 'Later'),
              ),
              const SizedBox(width: AppSpacing.xs),
              FilledButton.tonalIcon(
                onPressed: onBackup,
                icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                label: Text(isPersian ? 'پشتیبان‌گیری' : 'Back up now'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
