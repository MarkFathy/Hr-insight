import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/utils/navigation_helper.dart';
import 'package:hr_app/features/manager_departments/domain/entities/departments_entity.dart';
import 'package:hr_app/features/manager_departments/presentation/bloc/departments_bloc.dart';
import 'package:hr_app/features/manager_departments/presentation/widgets/departments_form.dart';
import 'package:hr_app/features/manager_departments/presentation/widgets/job_card.dart';
import 'package:hr_app/features/manager_departments/presentation/widgets/job_form.dart';

export 'departments_indicator.dart';

class DepartmentCard extends StatelessWidget {
  final DepartmentDataEntity department;
  const DepartmentCard({required this.department, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = context.read<DepartmentsAndJobsBloc>();
    final jobs = department.jobs ?? [];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: context.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: context.radius.lgBorder,
          side: BorderSide(color: context.colors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: theme.copyWith(
            dividerColor: Colors.transparent,
            splashColor: theme.primaryColor.withValues(alpha: 0.08),
            highlightColor: theme.primaryColor.withValues(alpha: 0.04),
          ),
          child: ExpansionTile(
            key: ValueKey(department.id),
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            childrenPadding: const EdgeInsets.only(bottom: 12),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: context.radius.smBorder,
                color: context.colors.surfaceContainer,
                border: Border.all(color: context.colors.border),
              ),
              child: Icon(
                Icons.corporate_fare_rounded,
                color: context.colors.textSecondary,
                size: 20,
              ),
            ),
            title: Text(
              department.name ?? 'بدون اسم',
              style: context.typography.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: context.colors.textPrimary,
                fontSize: 15,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${jobs.length} وظائف',
                      style: TextStyle(
                        color: theme.primaryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.add_circle_outline_rounded,
                    color: theme.primaryColor,
                    size: 22,
                  ),
                  tooltip: 'إضافة وظيفة',
                  onPressed: () => _openAddJobScreen(context, bloc),
                ),
                IconButton(
                  icon: Icon(
                    Icons.edit_outlined,
                    color: Colors.white.withValues(alpha: 0.8),
                    size: 20,
                  ),
                  tooltip: 'تعديل القسم',
                  onPressed: () => _openEditDepartmentScreen(context, bloc),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                    size: 20,
                  ),
                  tooltip: 'حذف القسم',
                  onPressed: () => _showDeleteDepartmentDialog(context, bloc),
                ),
              ],
            ),
            children: [
              const Divider(height: 1, indent: 14, endIndent: 14),
              8.ph,
              if (jobs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 16,
                  ),
                  child: Column(
                    children: [
                      Text(
                        'لا توجد وظائف مضافة في هذا القسم حتى الآن',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                      8.ph,
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: theme.primaryColor,
                        ),
                        onPressed: () => _openAddJobScreen(context, bloc),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('إضافة وظيفة الآن'),
                      ),
                    ],
                  ),
                )
              else ...[
                ...jobs.map((e) => JobCard(job: e, deptId: department.id!)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openAddJobScreen(
    BuildContext context,
    DepartmentsAndJobsBloc bloc,
  ) async {
    final success = await NavigationHelper.nextScreen<bool>(
      context,
      JobFormScreen(
        departmentId: department.id!,
        departmentName: department.name,
        rebuild: () {
          bloc.add(const GetDepartmentsAndJobsEvent());
        },
      ),
    );
    if ((success ?? false) && context.mounted) {
      bloc.add(const GetDepartmentsAndJobsEvent());
    }
  }

  Future<void> _openEditDepartmentScreen(
    BuildContext context,
    DepartmentsAndJobsBloc bloc,
  ) async {
    final success = await NavigationHelper.nextScreen<bool>(
      context,
      DepartmentFormScreen(
        data: department,
        rebuild: () {
          bloc.add(const GetDepartmentsAndJobsEvent());
        },
      ),
    );
    if ((success ?? false) && context.mounted) {
      bloc.add(const GetDepartmentsAndJobsEvent());
    }
  }

  void _showDeleteDepartmentDialog(
    BuildContext context,
    DepartmentsAndJobsBloc bloc,
  ) {
    final theme = Theme.of(context);
    unawaited(
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: theme.scaffoldBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: Colors.red.withValues(alpha: 0.3)),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.delete_outline_rounded,
                color: Colors.redAccent,
                size: 24,
              ),
              8.pw,
              const Text(
                'تأكيد حذف القسم',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Text(
            'سيتم حذف قسم "${department.name}" وجميع الوظائف التابعة له نهائياً.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => NavigationHelper.pop(ctx),
              child: Text(
                'إلغاء',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                bloc.add(DeleteDepartmentsEvent(department.id!));
                NavigationHelper.pop(ctx);
              },
              child: const Text('حذف القسم'),
            ),
          ],
        ),
      ),
    );
  }
}
