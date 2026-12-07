import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_app/app/di/service_locator.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_back_button.dart';
import 'package:hr_app/core/shared/widgets/app_empty_state.dart';
import 'package:hr_app/core/shared/widgets/app_error_state.dart';
import 'package:hr_app/core/shared/widgets/app_loading.dart';
import 'package:hr_app/core/utils/connectivity_auto_restore_mixin.dart';
import 'package:hr_app/features/employee_leaves/presentation/bloc/leaves_bloc.dart';
import 'package:hr_app/features/employee_leaves/presentation/widgets/card_indicator.dart';
import 'package:hr_app/features/employee_leaves/presentation/widgets/leave_card.dart';
import 'package:hr_app/features/employee_leaves/presentation/widgets/leave_form.dart';

class LeavesPage extends StatefulWidget {
  static const routeName = '/leaves';
  const LeavesPage({super.key});

  @override
  State<LeavesPage> createState() => _LeavesPageState();
}

class _LeavesPageState extends State<LeavesPage>
    with AutoConnectivityRestoreMixin {
  late final LeavesBloc _bloc;
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _bloc = sl<LeavesBloc>()..add(const GetLeavesEvent());
  }

  @override
  void onConnectivityRestored() {
    _bloc.add(const GetLeavesEvent());
  }

  @override
  void dispose() {
    unawaited(_bloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _bloc,
    child: Builder(
      builder: (screenCtx) => Scaffold(
        appBar: AppBar(
          title: const Text('طلبات الإجازات'),
          leading: const AppBackButton(),
          centerTitle: true,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            await showDialog<void>(
              context: screenCtx,
              builder: (ctx) => const LeaveForm(),
            );
            if (screenCtx.mounted) {
              screenCtx.read<LeavesBloc>().add(const GetLeavesEvent());
            }
          },
          backgroundColor: screenCtx.colors.primary,
          foregroundColor: const Color(0xFF0B0D14),
          elevation: 0,
          icon: const Icon(Icons.add_rounded),
          label: Text(
            'طلب إجازة',
            style: screenCtx.typography.labelLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0B0D14),
            ),
          ),
        ),
        body: RefreshIndicator(
          color: screenCtx.colors.primary,
          backgroundColor: screenCtx.colors.surface,
          onRefresh: () async {
            final bloc = screenCtx.read<LeavesBloc>();
            final completer = Completer<void>();
            late final StreamSubscription<LeavesState> sub;
            sub = bloc.stream.listen((state) {
              if (state is! LeavesLoadingState) {
                if (!completer.isCompleted) completer.complete();
                unawaited(sub.cancel());
              }
            });
            bloc.add(const GetLeavesEvent());
            await completer.future.timeout(
              const Duration(seconds: 4),
              onTimeout: () {
                if (!completer.isCompleted) completer.complete();
                unawaited(sub.cancel());
              },
            );
          },
          child: BlocBuilder<LeavesBloc, LeavesState>(
            buildWhen: (prev, curr) =>
                curr is LeavesInitialState ||
                curr is LeavesLoadingState ||
                curr is LeavesLoadedState ||
                curr is LeavesErrorState,
            builder: (context, state) {
              if (state is LeavesLoadingState || state is LeavesInitialState) {
                return Semantics(
                  label: 'جاري تحميل طلبات الإجازات',
                  child: Column(
                    children: [
                      const _LeaveFilterBarSkeleton(),
                      const AppLoadingBar(isLoading: true),
                      Expanded(
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(0, 8, 0, 96),
                          itemCount: 6,
                          itemBuilder: (context, index) =>
                              const ListIndicator(),
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (state is LeavesLoadedState) {
                final leavesList = state.leaves.data ?? [];
                if (leavesList.isEmpty) {
                  return LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: AppEmptyState(
                          icon: Icons.beach_access_rounded,
                          title: 'لا توجد طلبات إجازة سابقة',
                          subtitle:
                              'يمكنك تقديم طلب إجازة اعتيادية أو عارضة الآن',
                          actionLabel: 'تقديم طلب إجازة',
                          onAction: () async {
                            await showDialog<void>(
                              context: screenCtx,
                              builder: (ctx) => const LeaveForm(),
                            );
                            if (screenCtx.mounted) {
                              screenCtx.read<LeavesBloc>().add(
                                const GetLeavesEvent(),
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  );
                }

                final pendingCount = leavesList
                    .where((l) => l.status == null || l.status == 'pending')
                    .length;
                final approvedCount = leavesList
                    .where((l) => l.status == 'approved')
                    .length;
                final rejectedCount = leavesList
                    .where((l) => l.status == 'rejected')
                    .length;

                final filteredList = switch (_selectedStatus) {
                  'pending' =>
                    leavesList
                        .where((l) => l.status == null || l.status == 'pending')
                        .toList(),
                  final status? =>
                    leavesList.where((l) => l.status == status).toList(),
                  null => leavesList,
                };

                return Column(
                  children: [
                    _LeaveStatusFilterBar(
                      selectedStatus: _selectedStatus,
                      totalCount: leavesList.length,
                      pendingCount: pendingCount,
                      approvedCount: approvedCount,
                      rejectedCount: rejectedCount,
                      onSelect: (status) =>
                          setState(() => _selectedStatus = status),
                    ),
                    Expanded(
                      child: filteredList.isEmpty
                          ? const AppEmptyState(
                              icon: Icons.filter_list_off_rounded,
                              title: 'لا توجد طلبات في هذه الحالة',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(0, 8, 0, 96),
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: filteredList.length,
                              itemBuilder: (context, index) => LeaveCard(
                                leave:
                                    filteredList[filteredList.length -
                                        1 -
                                        index],
                              ),
                            ),
                    ),
                  ],
                );
              }

              if (state is LeavesErrorState) {
                return LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: AppErrorState(
                        message: state.message,
                        onRetry: () => screenCtx.read<LeavesBloc>().add(
                          const GetLeavesEvent(),
                        ),
                      ),
                    ),
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    ),
  );
}

class _LeaveStatusFilterBar extends StatelessWidget {
  final String? selectedStatus;
  final int totalCount;
  final int pendingCount;
  final int approvedCount;
  final int rejectedCount;
  final ValueChanged<String?> onSelect;

  const _LeaveStatusFilterBar({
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
          _FilterChipItem(
            label: 'الكل',
            count: totalCount,
            isSelected: selectedStatus == null,
            onTap: () => onSelect(null),
          ),
          8.pw,
          _FilterChipItem(
            label: 'قيد الانتظار',
            count: pendingCount,
            isSelected: selectedStatus == 'pending',
            onTap: () => onSelect('pending'),
          ),
          8.pw,
          _FilterChipItem(
            label: 'مقبولة',
            count: approvedCount,
            isSelected: selectedStatus == 'approved',
            onTap: () => onSelect('approved'),
          ),
          8.pw,
          _FilterChipItem(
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

class _FilterChipItem extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipItem({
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

typedef LeavesScreen = LeavesPage;

class _LeaveFilterBarSkeleton extends StatelessWidget {
  const _LeaveFilterBarSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: AppShimmer(
        child: Row(
          children: [
            AppSkeletonBox(
              width: 62,
              height: 30,
              borderRadius: context.radius.smBorder,
            ),
            8.pw,
            AppSkeletonBox(
              width: 92,
              height: 30,
              borderRadius: context.radius.smBorder,
            ),
            8.pw,
            AppSkeletonBox(
              width: 68,
              height: 30,
              borderRadius: context.radius.smBorder,
            ),
            8.pw,
            AppSkeletonBox(
              width: 72,
              height: 30,
              borderRadius: context.radius.smBorder,
            ),
          ],
        ),
      ),
    );
  }
}
