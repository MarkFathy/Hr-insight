import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/utils/entrance_fader.dart';

class MoreCard extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final IconData? icon;
  final bool isDestructive;

  const MoreCard({
    required this.title,
    required this.onTap,
    super.key,
    this.icon,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final itemColor = isDestructive
        ? context.colors.error
        : context.colors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: EntranceFader(
        delay: const Duration(milliseconds: 80),
        child: Material(
          color: context.colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: context.radius.mdBorder,
            side: BorderSide(
              color: isDestructive
                  ? context.colors.error.withValues(alpha: 0.24)
                  : context.colors.border,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDestructive
                            ? context.colors.error.withValues(alpha: 0.12)
                            : context.colors.surfaceContainer,
                        borderRadius: context.radius.smBorder,
                      ),
                      child: Icon(icon, color: itemColor, size: 18),
                    ),
                    12.pw,
                  ],
                  Expanded(
                    child: Text(
                      title,
                      style: context.typography.titleSmall.copyWith(
                        color: isDestructive
                            ? context.colors.error
                            : context.colors.textPrimary,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: context.colors.textTertiary,
                    size: 14,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
