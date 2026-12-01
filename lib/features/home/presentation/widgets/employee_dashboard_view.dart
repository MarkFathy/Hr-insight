import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_button.dart';
import 'package:hr_app/core/shared/widgets/app_section_header.dart';
import 'package:hr_app/core/shared/widgets/app_snack_bar.dart';
import 'package:hr_app/core/utils/navigation_helper.dart';
import 'package:hr_app/features/employee_attendance/domain/entities/attendance_entity.dart';
import 'package:hr_app/features/employee_attendance/presentation/bloc/attendance_bloc.dart';
import 'package:hr_app/features/home/presentation/widgets/attendance_confirmation_dialog.dart';
import 'package:intl/intl.dart' as intl;

/// Redesigned employee home dashboard built around a unified shift timecard,
/// live monthly attendance metrics, and quick navigation actions.
class EmployeeDashboardView extends StatelessWidget {
  const EmployeeDashboardView({super.key});

  static final intl.DateFormat _dateFormatter = intl.DateFormat('yyyy-MM-dd');
  static final intl.DateFormat _monthFormatter = intl.DateFormat('yyyy-MM');

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<AttendanceBloc, AttendanceState>(
        listener: (context, state) {
          if (state is AttendanceSignedState) {
            showBar(state.message, context, isSuccess: true);
          } else if (state is AttendanceErrorState) {
            showBar(state.message, context, isError: true);
          }
        },
        buildWhen: (prev, curr) =>
            curr is AttendanceLoadingState ||
            curr is AttendanceLoadedState ||
            curr is AttendanceInitialState,
        builder: (context, state) {
          final bloc = context.read<AttendanceBloc>();
          final attendanceEntity = switch (state) {
            AttendanceLoadedState(:final attendance) => attendance,
            _ => bloc.attendance,
          };

          final todayRecord = attendanceEntity?.getTodayRecord();
          final isAttended = todayRecord != null;
          final depTimeStr = todayRecord?.departureTime?.trim();
          final isSignedOut =
              depTimeStr != null &&
              depTimeStr.isNotEmpty &&
              depTimeStr != 'null' &&
              depTimeStr != '00:00:00';
          final isLoading = state is AttendanceLoadingState;
          final hasData = attendanceEntity != null;

          final currentMonthPrefix = _monthFormatter.format(DateTime.now());
          final attendedThisMonth =
              attendanceEntity?.data
                  ?.where((r) => (r.date ?? '').startsWith(currentMonthPrefix))
                  .map((r) => r.date)
                  .toSet()
                  .length ??
              0;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _EmployeeShiftTimecard(
                  todayRecord: todayRecord,
                  isAttended: isAttended,
                  isSignedOut: isSignedOut,
                  isLoading: isLoading,
                  hasData: hasData,
                  onSignTap: () {
                    final todayStr = _dateFormatter.format(DateTime.now());
                    unawaited(
                      AttendanceConfirmationDialog.show(
                        context: context,
                        isCheckIn: !isAttended,
                        todayRecord: todayRecord,
                        onConfirm: () {
                          bloc.add(
                            SignEvent(
                              isAttend: !isAttended,
                              attendanceId: todayRecord?.id,
                              date: todayStr,
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
                16.ph,
                _EmployeeMonthlyMetrics(
                  attendedDaysCount: attendedThisMonth,
                  isAttended: isAttended,
                  isSignedOut: isSignedOut,
                ),
                24.ph,
                const AppSectionHeader(
                  title: 'الإجراءات السريعة',
                  icon: Icons.bolt_rounded,
                ),
                8.ph,
                Row(
                  children: [
                    Expanded(
                      child: _CompactNavTile(
                        icon: Icons.calendar_month_rounded,
                        title: 'الحضور الشهري',
                        subtitle: 'السجل والأيام',
                        onTap: () => NavigationHelper.nextScreenNamed<void>(
                          context,
                          '/attendance',
                        ),
                      ),
                    ),
                    12.pw,
                    Expanded(
                      child: _CompactNavTile(
                        icon: Icons.assignment_outlined,
                        title: 'طلبات الإجازات',
                        subtitle: 'متابعة الحالة',
                        onTap: () => NavigationHelper.nextScreenNamed<void>(
                          context,
                          '/leaves',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
}

class _EmployeeShiftTimecard extends StatefulWidget {
  final AttendanceDataEntity? todayRecord;
  final bool isAttended;
  final bool isSignedOut;
  final bool isLoading;
  final bool hasData;
  final VoidCallback onSignTap;

  const _EmployeeShiftTimecard({
    required this.todayRecord,
    required this.isAttended,
    required this.isSignedOut,
    required this.isLoading,
    required this.hasData,
    required this.onSignTap,
  });

  @override
  State<_EmployeeShiftTimecard> createState() => _EmployeeShiftTimecardState();
}

class _EmployeeShiftTimecardState extends State<_EmployeeShiftTimecard> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final checkIn = widget.todayRecord?.getAdjustedAttendanceTime();
    final checkOut = widget.todayRecord?.getAdjustedDepartureTime();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: context.radius.lgBorder,
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'الوقت الحالي',
            style: context.typography.labelSmall.copyWith(
              color: context.colors.textTertiary,
            ),
          ),
          4.ph,
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              intl.DateFormat('hh:mm a').format(_now),
              textAlign: TextAlign.end,
              style: context.typography.numeric.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: context.colors.textPrimary,
                height: 1.1,
              ),
            ),
          ),
          16.ph,
          Divider(color: context.colors.divider, height: 1),
          16.ph,
          Row(
            children: [
              Expanded(
                child: _ShiftTimeColumn(
                  label: 'وقت الحضور',
                  value: checkIn ?? '--:--',
                  accentColor: checkIn != null
                      ? context.colors.primary
                      : context.colors.textTertiary,
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: context.colors.divider,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 16),
                  child: _ShiftTimeColumn(
                    label: 'وقت الإنصراف',
                    value: widget.isSignedOut ? (checkOut ?? '--:--') : '--:--',
                    accentColor: widget.isSignedOut
                        ? context.colors.success
                        : context.colors.textTertiary,
                  ),
                ),
              ),
            ],
          ),
          20.ph,
          if (widget.isAttended && widget.isSignedOut)
            Container(
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.colors.surfaceContainer,
                borderRadius: context.radius.smBorder,
                border: Border.all(color: context.colors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: context.colors.success,
                  ),
                  8.pw,
                  Text(
                    'تم تسجيل الحضور والإنصراف لليوم',
                    style: context.typography.labelMedium.copyWith(
                      color: context.colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          else
            AppButton(
              margin: EdgeInsets.zero,
              title: widget.isAttended ? 'تسجيل الإنصراف' : 'تسجيل الحضور',
              icon: widget.isAttended
                  ? Icons.logout_rounded
                  : Icons.fingerprint_rounded,
              isLoading: widget.isLoading || !widget.hasData,
              onTap: widget.onSignTap,
            ),
        ],
      ),
    );
  }
}

class _ShiftTimeColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color accentColor;

  const _ShiftTimeColumn({
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: context.typography.labelSmall.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
      4.ph,
      Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          value,
          style: context.typography.numeric.copyWith(
            color: accentColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}

class _EmployeeMonthlyMetrics extends StatelessWidget {
  final int attendedDaysCount;
  final bool isAttended;
  final bool isSignedOut;

  const _EmployeeMonthlyMetrics({
    required this.attendedDaysCount,
    required this.isAttended,
    required this.isSignedOut,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _StatCard(
          label: 'حضور الشهر',
          value: '$attendedDaysCount',
          meta: 'يوم مسجل',
        ),
      ),
      12.pw,
      Expanded(
        child: _StatCard(
          label: 'ساعات اليوم',
          value: isSignedOut
              ? 'مكتمل'
              : isAttended
              ? 'نشط'
              : '—',
          meta: isSignedOut
              ? 'تم الإنصراف'
              : isAttended
              ? 'جاري العمل'
              : 'بانتظار البصمة',
        ),
      ),
    ],
  );
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String meta;

  const _StatCard({
    required this.label,
    required this.value,
    required this.meta,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: context.radius.mdBorder,
      border: Border.all(color: context.colors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.typography.labelSmall.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        8.ph,
        Text(
          value,
          style: context.typography.numeric.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: context.colors.textPrimary,
            height: 1.1,
          ),
        ),
        4.ph,
        Text(
          meta,
          style: context.typography.labelSmall.copyWith(
            color: context.colors.textTertiary,
          ),
        ),
      ],
    ),
  );
}

class _CompactNavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _CompactNavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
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
                color: context.colors.textSecondary,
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
