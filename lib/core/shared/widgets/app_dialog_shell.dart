import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';

/// Standardized Ink-themed modal dialog shell with a structured header,
/// hairline dividers, scrollable body, and optional footer actions.
class AppDialogShell extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Widget child;
  final Widget? footer;
  final double maxWidth;
  final EdgeInsetsGeometry contentPadding;
  final bool showCloseButton;

  const AppDialogShell({
    required this.title,
    required this.child,
    super.key,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.footer,
    this.maxWidth = 420,
    this.contentPadding = const EdgeInsets.all(20),
    this.showCloseButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveIconColor = iconColor ?? context.colors.primary;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: context.radius.lgBorder,
            border: Border.all(color: context.colors.border),
          ),
          child: ClipRRect(
            borderRadius: context.radius.lgBorder,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Row(
                    children: [
                      if (icon != null) ...[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: context.colors.surfaceContainer,
                            borderRadius: context.radius.smBorder,
                            border: Border.all(color: context.colors.border),
                          ),
                          child: Icon(icon, color: effectiveIconColor, size: 18),
                        ),
                        12.pw,
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: context.typography.titleMedium.copyWith(
                                color: context.colors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (subtitle != null) ...[
                              2.ph,
                              Text(
                                subtitle!,
                                style: context.typography.bodySmall.copyWith(
                                  color: context.colors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (showCloseButton)
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          tooltip: 'إغلاق',
                          icon: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: context.colors.textSecondary,
                          ),
                          style: IconButton.styleFrom(
                            minimumSize: const Size(40, 40),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                    ],
                  ),
                ),
                Divider(color: context.colors.divider, height: 1),
                Flexible(
                  child: SingleChildScrollView(
                    padding: contentPadding,
                    child: child,
                  ),
                ),
                if (footer != null) ...[
                  Divider(color: context.colors.divider, height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: footer,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
