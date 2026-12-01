import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_section_header.dart';
import 'package:hr_app/core/utils/navigation_helper.dart';

class ManagerGrid extends StatelessWidget {
  const ManagerGrid({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section 1: Daily Operations
        const AppSectionHeader(
          title: 'العمليات اليومية',
          icon: Icons.bolt_rounded,
        ),
        8.ph,
        Row(
          children: [
            Expanded(
              child: _ManagerNavTile(
                icon: Icons.fact_check_outlined,
                title: 'حضور الموظفين',
                subtitle: 'متابعة البصمة اليومية',
                accentIcon: true,
                onTap: () => NavigationHelper.nextScreenNamed<void>(
                  context,
                  '/manager-attendance',
                ),
              ),
            ),
            12.pw,
            Expanded(
              child: _ManagerNavTile(
                icon: Icons.event_available_rounded,
                title: 'طلبات الإجازات',
                subtitle: 'الموافقة والرفض',
                accentIcon: true,
                onTap: () => NavigationHelper.nextScreenNamed<void>(
                  context,
                  '/manager-leaves',
                ),
              ),
            ),
          ],
        ),
        24.ph,
        // Section 2: Organization & Company Structure
        const AppSectionHeader(
          title: 'إدارة الهيكل المؤسسي',
          icon: Icons.corporate_fare_rounded,
        ),
        8.ph,
        Row(
          children: [
            Expanded(
              child: _ManagerNavTile(
                icon: Icons.location_on_outlined,
                title: 'الفروع والمكاتب',
                subtitle: 'المواقع والنطاق الجغرافي',
                onTap: () =>
                    NavigationHelper.nextScreenNamed<void>(context, '/offices'),
              ),
            ),
            12.pw,
            Expanded(
              child: _ManagerNavTile(
                icon: Icons.people_outline_rounded,
                title: 'فريق الموظفين',
                subtitle: 'سجلات وبيانات الفريق',
                onTap: () => NavigationHelper.nextScreenNamed<void>(
                  context,
                  '/employees',
                ),
              ),
            ),
          ],
        ),
        12.ph,
        Material(
          color: context.colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: context.radius.mdBorder,
            side: BorderSide(color: context.colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () =>
                NavigationHelper.nextScreenNamed<void>(context, '/departments'),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainer,
                      borderRadius: context.radius.smBorder,
                      border: Border.all(color: context.colors.border),
                    ),
                    child: Icon(
                      Icons.account_tree_outlined,
                      color: context.colors.textSecondary,
                      size: 20,
                    ),
                  ),
                  12.pw,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الأقسام والوظائف والمسميات',
                          style: context.typography.titleSmall.copyWith(
                            fontWeight: FontWeight.w600,
                            color: context.colors.textPrimary,
                          ),
                        ),
                        2.ph,
                        Text(
                          'إدارة الهيكل الوظيفي وتعيين المسميات',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.typography.bodySmall.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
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
      ],
    ),
  );
}

class _ManagerNavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool accentIcon;

  const _ManagerNavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.accentIcon = false,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: context.radius.mdBorder,
      side: BorderSide(color: context.colors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: context.colors.surfaceContainer,
                borderRadius: context.radius.smBorder,
                border: Border.all(color: context.colors.border),
              ),
              child: Icon(
                icon,
                color: accentIcon
                    ? context.colors.primary
                    : context.colors.textSecondary,
                size: 18,
              ),
            ),
            12.ph,
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.typography.titleSmall.copyWith(
                color: context.colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            2.ph,
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.typography.bodySmall.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
