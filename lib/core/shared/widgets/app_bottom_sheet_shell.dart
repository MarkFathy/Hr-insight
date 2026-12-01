import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';

/// Standardized Ink-themed modal bottom sheet shell with drag handle,
/// structured header, hairline divider, and keyboard-aware body.
class AppBottomSheetShell extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Widget child;
  final double maxHeightFactor;
  final EdgeInsetsGeometry contentPadding;

  const AppBottomSheetShell({
    required this.title,
    required this.child,
    super.key,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.maxHeightFactor = 0.85,
    this.contentPadding = const EdgeInsets.fromLTRB(20, 16, 20, 20),
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final effectiveIconColor = iconColor ?? context.colors.primary;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        // border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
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
                              style: context.typography.bodySmall.copyWith(color: context.colors.textSecondary),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'إغلاق',
                      icon: Icon(Icons.close_rounded, size: 20, color: context.colors.textSecondary),
                      style: IconButton.styleFrom(minimumSize: const Size(40, 40), padding: EdgeInsets.zero),
                    ),
                  ],
                ),
              ),
              Divider(color: context.colors.divider, height: 1),
              Flexible(
                child: SingleChildScrollView(padding: contentPadding, child: child),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
