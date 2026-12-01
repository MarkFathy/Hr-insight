import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_dialog_shell.dart';
import 'package:hr_app/core/utils/connectivity_auto_restore_mixin.dart';

/// Confirmation dialog asking the user to confirm logging out of their account.
class LogoutConfirmationDialog extends StatefulWidget {
  final VoidCallback onConfirm;

  const LogoutConfirmationDialog({required this.onConfirm, super.key});

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onConfirm,
  }) => showDialog<void>(
    context: context,
    builder: (ctx) => LogoutConfirmationDialog(onConfirm: onConfirm),
  );

  @override
  State<LogoutConfirmationDialog> createState() =>
      _LogoutConfirmationDialogState();
}

class _LogoutConfirmationDialogState extends State<LogoutConfirmationDialog>
    with AutoConnectivityRestoreMixin {
  @override
  void onConnectivityRestored() {}

  @override
  Widget build(BuildContext context) => AppDialogShell(
    title: 'تسجيل الخروج',
    icon: Icons.logout_rounded,
    iconColor: context.colors.error,
    maxWidth: 380,
    footer: Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
        ),
        12.pw,
        Expanded(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.error,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 48),
              shape: RoundedRectangleBorder(
                borderRadius: context.radius.smBorder,
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              widget.onConfirm();
            },
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: Text(
              'تأكيد الخروج',
              style: context.typography.labelLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ),
    child: Text(
      'هل أنت متأكد من رغبتك في تسجيل الخروج من الحساب؟',
      style: context.typography.body.copyWith(
        color: context.colors.textSecondary,
      ),
    ),
  );
}
