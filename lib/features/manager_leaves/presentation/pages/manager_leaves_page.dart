import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_app/app/di/service_locator.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_back_button.dart';
import 'package:hr_app/core/shared/widgets/app_empty_state.dart';
import 'package:hr_app/core/shared/widgets/app_error_state.dart';
import 'package:hr_app/core/utils/connectivity_auto_restore_mixin.dart';
import 'package:hr_app/features/authentication/domain/entities/employee_entity.dart';
import 'package:hr_app/features/employee_leaves/domain/entities/leaves_entity.dart';
import 'package:hr_app/features/employee_leaves/presentation/widgets/card_indicator.dart';
import 'package:hr_app/features/employee_leaves/presentation/widgets/leave_card.dart';
import 'package:hr_app/features/manager_employees/domain/entities/employees_entity.dart';
import 'package:hr_app/features/manager_employees/presentation/bloc/employees_bloc.dart';
import 'package:hr_app/features/manager_employees/presentation/widgets/employee_picker_sheet.dart';
import 'package:hr_app/features/manager_leaves/presentation/bloc/manager_leaves_bloc.dart';
import 'package:shimmer/shimmer.dart';

class ManagerLeavesPage extends StatefulWidget {
  static const routeName = '/manager-leaves';
  const ManagerLeavesPage({super.key});

  @override
  State<ManagerLeavesPage> createState() => _ManagerLeavesPageState();
}

class _ManagerLeavesPageState extends State<ManagerLeavesPage>
    with AutoConnectivityRestoreMixin {
  int? _selectedId;
  String? _selectedStatus;
  late final ManagerLeavesBloc _leavesBloc;
  late final EmployeesBloc _employeesBloc;

  @override
  void initState() {
    super.initState();
    _leavesBloc = sl<ManagerLeavesBloc>()..add(const GetManagerLeavesEvent());
    _employeesBloc = sl<EmployeesBloc>()..add(const GetEmployeesEvent());
  }

  @override
  void onConnectivityRestored() {
    _leavesBloc.add(const GetManagerLeavesEvent());
    _employeesBloc.add(const GetEmployeesEvent());
  }

  @override
  void dispose() {
    unawaited(_leavesBloc.close());
    unawaited(_employeesBloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _leavesBloc),
      BlocProvider.value(value: _employeesBloc),
    ],
    child: Builder(
      builder: (screenCtx) => Scaffold(
        appBar: AppBar(
          title: const Text('طلبات الإنصراف والإجازات'),
          leading: const AppBackButton(),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: _ManagerLeavesEmployeePicker(
                selectedId: _selectedId,
                onSelected: (emp) {
                  setState(() {
                    _selectedId = emp?.id;
                  });
                },
              ),
            ),
          ),
        ),
        body: RefreshIndicator(
          color: screenCtx.colors.primary,
          backgroundColor: screenCtx.colors.surface,
          onRefresh: () async {
            screenCtx.read<ManagerLeavesBloc>().add(
              const GetManagerLeavesEvent(),
            );
            screenCtx.read<EmployeesBloc>().add(const GetEmployeesEvent());
          },
          child: _LeavesListBody(
            selectedId: _selectedId,
            selectedStatus: _selectedStatus,
            onStatusSelected: (status) =>
                setState(() => _selectedStatus = status),
          ),
        ),
      ),
    ),
  );
}

class _ManagerLeavesEmployeePicker extends StatelessWidget {
  final int? selectedId;
  final ValueChanged<EmployeeDataEntity?> onSelected;

  const _ManagerLeavesEmployeePicker({
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BlocSelector<
      EmployeesBloc,
      EmployeesState,
      ({bool isLoading, List<EmployeeDataEntity> employees})
    >(
      selector: (state) {
        if (state is EmployeesLoadedState) {
          return (isLoading: false, employees: state.employees.data ?? []);
        }
        return (
          isLoading: state is EmployeesLoadingState,
          employees: const <EmployeeDataEntity>[],
        );
      },
      builder: (context, data) {
        if (data.isLoading) {
          return Container(
            height: 44,
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: context.radius.smBorder,
              border: Border.all(color: colors.border),
            ),
            child: Center(
              child: Shimmer.fromColors(
                baseColor: colors.shimmerBase,
                highlightColor: colors.shimmerHighlight,
                child: const Text('جاري تحميل الموظفين'),
              ),
            ),
          );
        }

        final employeesList = data.employees;
        final selectedEmp = selectedId != null
            ? employeesList.firstWhere(
                (e) => e.id == selectedId,
                orElse: () => const EmployeeDataEntity(),
              )
            : null;

        return InkWell(
          onTap: () {
            unawaited(
              EmployeePickerSheet.show(
                context: context,
                employees: employeesList,
                selectedId: selectedId,
                onSelected: onSelected,
              ),
            );
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: colors.secondary,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selectedId != null
                    ? colors.primary
                    : colors.primary.withValues(alpha: 0.25),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selectedId != null
                      ? Icons.person_rounded
                      : Icons.groups_rounded,
                  color: colors.primary,
                  size: 20,
                ),
                10.pw,
                Expanded(
                  child: Text(
                    selectedEmp?.name ?? 'جميع الموظفين',
                    style: TextStyle(
                      color: selectedId != null ? colors.primary : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: colors.primary,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LeavesListBody extends StatelessWidget {
  final int? selectedId;
  final String? selectedStatus;
  final ValueChanged<String?> onStatusSelected;

  const _LeavesListBody({
    required this.selectedId,
    required this.selectedStatus,
    required this.onStatusSelected,
  });

  @override
  Widget build(BuildContext context) =>
      BlocSelector<
        ManagerLeavesBloc,
        ManagerLeavesState,
        ({bool isLoading, String? errorMessage, List<LeavesDataEntity> leaves})
      >(
        selector: (state) {
          if (state is ManagerLeavesLoadedState) {
            return (
              isLoading: false,
              errorMessage: null,
              leaves: state.leaves.data ?? const <LeavesDataEntity>[],
            );
          }
          if (state is LeavesErrorState) {
            return (
              isLoading: false,
              errorMessage: state.message,
              leaves: const <LeavesDataEntity>[],
            );
          }
          return (
            isLoading: state is ManagerLeavesLoadingState,
            errorMessage: null,
            leaves: const <LeavesDataEntity>[],
          );
        },
        builder: (context, leavesData) {
          if (leavesData.isLoading) {
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 10),
              itemCount: 8,
              itemBuilder: (context, index) => const ListIndicator(),
            );
          }

          if (leavesData.errorMessage != null) {
            return LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: AppErrorState(
                    message: leavesData.errorMessage!,
                    onRetry: () {
                      context.read<ManagerLeavesBloc>().add(
                        const GetManagerLeavesEvent(),
                      );
                      context.read<EmployeesBloc>().add(
                        const GetEmployeesEvent(),
                      );
                    },
                  ),
                ),
              ),
            );
          }

          // Get indexed employees map with stable Freezed entity selector
          return BlocSelector<EmployeesBloc, EmployeesState, EmployeesEntity?>(
            selector: (empState) =>
                empState is EmployeesLoadedState ? empState.employees : null,
            builder: (context, employeesEntity) {
              final empMap = <int, EmployeeDataEntity>{};
              final empList = employeesEntity?.data;
              if (empList != null) {
                for (final emp in empList) {
                  if (emp.id != null) {
                    empMap[emp.id!] = emp;
                  }
                }
              }
              final employeeLeaves = selectedId != null
                  ? leavesData.leaves
                        .where((e) => e.employeeId == selectedId)
                        .toList()
                  : leavesData.leaves;

              if (employeeLeaves.isEmpty) {
                return LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: AppEmptyState(
                        icon: Icons.event_busy_rounded,
                        title: 'لا توجد طلبات إجازة لعرضها',
                        subtitle: selectedId != null
                            ? 'لم يقم هذا الموظف بتقديم أي طلبات إجازة حتى الآن'
                            : 'لم يقم أي موظف بتقديم طلبات إجازة حتى الآن',
                      ),
                    ),
                  ),
                );
              }

              final pendingCount = employeeLeaves
                  .where((l) => l.status == null || l.status == 'pending')
                  .length;
              final approvedCount = employeeLeaves
                  .where((l) => l.status == 'approved')
                  .length;
              final rejectedCount = employeeLeaves
                  .where((l) => l.status == 'rejected')
                  .length;

              final filteredLeaves = switch (selectedStatus) {
                'pending' =>
                  employeeLeaves
                      .where((l) => l.status == null || l.status == 'pending')
                      .toList(),
                final status? =>
                  employeeLeaves.where((l) => l.status == status).toList(),
                null => employeeLeaves,
              };

              return Column(
                children: [
                  _ManagerLeaveFilterBar(
                    selectedStatus: selectedStatus,
                    totalCount: employeeLeaves.length,
                    pendingCount: pendingCount,
                    approvedCount: approvedCount,
                    rejectedCount: rejectedCount,
                    onSelect: onStatusSelected,
                  ),
                  Expanded(
                    child: filteredLeaves.isEmpty
                        ? const AppEmptyState(
                            icon: Icons.filter_list_off_rounded,
                            title: 'لا توجد طلبات في هذه الحالة',
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: filteredLeaves.length,
                            itemBuilder: (context, index) {
                              final leave = filteredLeaves[index];
                              final employee =
                                  empMap[leave.employeeId] ??
                                  const EmployeeDataEntity();

                              return LeaveCard(
                                key: ValueKey(leave.id),
                                leave: leave,
                                employeeDataEntity: employee,
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          );
        },
      );
}

class _ManagerLeaveFilterBar extends StatelessWidget {
  final String? selectedStatus;
  final int totalCount;
  final int pendingCount;
  final int approvedCount;
  final int rejectedCount;
  final ValueChanged<String?> onSelect;

  const _ManagerLeaveFilterBar({
    required this.selectedStatus,
    required this.totalCount,
    required this.pendingCount,
    required this.approvedCount,
    required this.rejectedCount,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(
      color: context.colors.surface,
      border: Border(bottom: BorderSide(color: context.colors.border)),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _ManagerFilterChip(
            label: 'الكل',
            count: totalCount,
            isSelected: selectedStatus == null,
            onTap: () => onSelect(null),
          ),
          8.pw,
          _ManagerFilterChip(
            label: 'قيد الانتظار',
            count: pendingCount,
            isSelected: selectedStatus == 'pending',
            onTap: () => onSelect('pending'),
          ),
          8.pw,
          _ManagerFilterChip(
            label: 'مقبولة',
            count: approvedCount,
            isSelected: selectedStatus == 'approved',
            onTap: () => onSelect('approved'),
          ),
          8.pw,
          _ManagerFilterChip(
            label: 'مرفوضة',
            count: rejectedCount,
            isSelected: selectedStatus == 'rejected',
            onTap: () => onSelect('rejected'),
          ),
        ],
      ),
    ),
  );
}

class _ManagerFilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _ManagerFilterChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: context.radius.smBorder,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected
            ? context.colors.primary
            : context.colors.surfaceContainer,
        borderRadius: context.radius.smBorder,
        border: Border.all(
          color: isSelected ? context.colors.primary : context.colors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: context.typography.labelSmall.copyWith(
              color: isSelected
                  ? const Color(0xFF0B0D14)
                  : context.colors.textPrimary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
          6.pw,
          Text(
            '$count',
            style: context.typography.numeric.copyWith(
              fontSize: 12,
              color: isSelected
                  ? const Color(0xFF0B0D14)
                  : context.colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

typedef ManagerLeavesScreen = ManagerLeavesPage;
