import 'package:flutter/material.dart';
import 'package:hr_app/core/constants/app_images.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/utils/navigation_helper.dart';
import 'package:hr_app/features/employee_leaves/presentation/widgets/leave_form.dart';
import 'package:hr_app/features/home/presentation/widgets/grid_item.dart';

class EmployeeGrid extends StatelessWidget {
  const EmployeeGrid({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Quick Action: Request Leave Featured Banner
        InkWell(
          onTap: () => showDialog<void>(
            context: context,
            builder: (context) => const LeaveForm(),
          ),
          borderRadius: context.radius.lgBorder,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: context.radius.lgBorder,
              border: Border.all(color: context.colors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: context.colors.primary.withValues(alpha: 0.12),
                    borderRadius: context.radius.smBorder,
                    border: Border.all(
                      color: context.colors.primary.withValues(alpha: 0.24),
                    ),
                  ),
                  child: Icon(
                    Icons.add_circle_outline_rounded,
                    color: context.colors.primary,
                    size: 24,
                  ),
                ),
                12.pw,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تقديم طلب إجازة جديد',
                        style: context.typography.titleMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colors.textPrimary,
                          fontSize: 15,
                        ),
                      ),
                      4.ph,
                      Text(
                        'إرسال طلب إجازة اعتيادية أو عارضة للإدارة',
                        style: context.typography.bodySmall.copyWith(
                          color: context.colors.textSecondary,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: context.colors.textTertiary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        24.ph,
        // 2-Column Balanced Grid for Records
        Row(
          children: [
            Expanded(
              child: GridItem(
                asset: AppImages.attendance,
                title: 'سجل الحضور الشهري',
                subtitle: 'عرض تقويم الحضور',
                onTap: () => NavigationHelper.nextScreenNamed<void>(
                  context,
                  '/attendance',
                ),
              ),
            ),
            14.pw,
            Expanded(
              child: GridItem(
                asset: AppImages.leaves,
                title: 'طلبات الإجازات',
                subtitle: 'متابعة حالة الطلبات',
                onTap: () =>
                    NavigationHelper.nextScreenNamed<void>(context, '/leaves'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
