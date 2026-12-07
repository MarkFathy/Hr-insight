import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_error_state.dart';
import 'package:hr_app/core/shared/widgets/app_loading.dart';
import 'package:hr_app/core/utils/connectivity_auto_restore_mixin.dart';
import 'package:hr_app/features/employee_attendance/domain/entities/attendance_entity.dart';
import 'package:hr_app/features/employee_attendance/presentation/widgets/day_indicator.dart';
import 'package:hr_app/features/manager_attendance/data/models/attendance_params.dart';
import 'package:hr_app/features/manager_attendance/domain/entities/manager_attendance_entity.dart';
import 'package:hr_app/features/manager_attendance/presentation/bloc/manager_attendance_bloc.dart';
import 'package:hr_app/features/manager_attendance/presentation/widgets/manager_day_widget.dart';
import 'package:intl/intl.dart';

class ManagerMonthlySignaturesCalendar extends StatefulWidget {
  final int? employeeId;
  const ManagerMonthlySignaturesCalendar({super.key, this.employeeId});

  @override
  State<ManagerMonthlySignaturesCalendar> createState() =>
      _ManagerMonthlySignaturesCalendarState();
}

class _ManagerMonthlySignaturesCalendarState
    extends State<ManagerMonthlySignaturesCalendar>
    with AutoConnectivityRestoreMixin {
  late final EventController _eventController;
  DateTime _currentMonth = DateTime.now();
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  static final DateTime _minMonth = DateTime(2020);
  static final DateTime _maxMonth = DateTime(2035);

  static const List<String> _weekDays = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  @override
  void initState() {
    super.initState();
    _eventController = EventController();
  }

  @override
  void onConnectivityRestored() {
    if (widget.employeeId != null && mounted) {
      context.read<ManagerAttendanceBloc>().add(
        LoadManagerAttendanceEvent(
          ManagerAttendanceParams(
            employeeId: widget.employeeId.toString(),
            date: _currentMonth,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _eventController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.typography;

    return BlocBuilder<ManagerAttendanceBloc, ManagerAttendanceState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        if (state is ManagerAttendanceStateError) {
          return AppErrorState(
            message: state.message,
            onRetry: widget.employeeId != null
                ? () => context.read<ManagerAttendanceBloc>().add(
                    LoadManagerAttendanceEvent(
                      ManagerAttendanceParams(
                        employeeId: widget.employeeId.toString(),
                        date: _currentMonth,
                      ),
                    ),
                  )
                : null,
          );
        }

        // Build an O(1) lookup map of attendance records with precomputed formatted times
        final attendanceMap = <String, _ManagerDayEntry>{};
        if (state is ManagerAttendanceStateLoaded &&
            state.attendance?.data != null) {
          for (final record in state.attendance!.data!) {
            if (record.date != null) {
              final attTime = record.attendanceTime != null
                  ? (AttendanceDataEntity.formatServerTime(
                          time: record.attendanceTime,
                          date: record.date,
                          isoTimestamp: record.createdAt,
                        ) ??
                        record.attendanceTime)
                  : null;
              final depTime = record.departureTime != null
                  ? (AttendanceDataEntity.formatServerTime(
                          time: record.departureTime,
                          date: record.date,
                          isoTimestamp: record.updatedAt,
                        ) ??
                        record.departureTime)
                  : null;

              final existing = attendanceMap[record.date!];
              if (existing == null) {
                attendanceMap[record.date!] = _ManagerDayEntry(
                  data: record,
                  formattedAttendanceTime: attTime,
                  formattedDepartureTime: depTime,
                );
              } else {
                final mergedAtt = (attTime != null && attTime.isNotEmpty)
                    ? attTime
                    : existing.formattedAttendanceTime;
                final mergedDep = (depTime != null && depTime.isNotEmpty)
                    ? depTime
                    : existing.formattedDepartureTime;
                attendanceMap[record.date!] = _ManagerDayEntry(
                  data: (depTime != null && depTime.isNotEmpty)
                      ? record
                      : existing.data,
                  formattedAttendanceTime: mergedAtt,
                  formattedDepartureTime: mergedDep,
                );
              }
            }
          }
        }

        final monthPrefix = DateFormat('yyyy-MM').format(_currentMonth);
        var monthTotalDays = 0;
        var monthCompletedDays = 0;
        for (final entry in attendanceMap.entries) {
          if (entry.key.startsWith(monthPrefix)) {
            monthTotalDays++;
            final dep = entry.value.formattedDepartureTime?.trim();
            if (dep != null &&
                dep.isNotEmpty &&
                dep != 'null' &&
                dep != '00:00:00') {
              monthCompletedDays++;
            }
          }
        }

        final isLoading = state is ManagerAttendanceStateLoading;

        return AppShimmerScope(
          isLoading: isLoading,
          child: Column(
            children: [
              _ManagerAttendanceSummaryBar(
                totalDays: monthTotalDays,
                completedDays: monthCompletedDays,
                isLoading: isLoading,
              ),
              AppLoadingBar(isLoading: isLoading),
              Expanded(
                child: MonthView(
                  controller: _eventController,
                  monthViewStyle: MonthViewStyle(
                    showBorder: false,
                    minMonth: _minMonth,
                    maxMonth: _maxMonth,
                    initialMonth: _currentMonth,
                    useAvailableVerticalSpace: true,
                    pagePhysics: const NeverScrollableScrollPhysics(),
                    pageViewPhysics: const PageScrollPhysics(),
                  ),
                  monthViewThemeSettings: MonthViewThemeSettings(
                    headerStyle: HeaderStyle(
                      leftIconConfig: IconDataConfig(
                        color: colors.textSecondary,
                        size: 20,
                      ),
                      rightIconConfig: IconDataConfig(
                        color: colors.textSecondary,
                        size: 20,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        border: Border(
                          bottom: BorderSide(color: colors.border),
                        ),
                      ),
                      headerTextStyle: typography.titleMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  monthViewBuilders: MonthViewBuilders(
                    weekDayBuilder: (day) => Material(
                      color: colors.surfaceContainer,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            _weekDays[day % _weekDays.length],
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: typography.labelSmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    cellBuilder:
                        (date, events, isToday, isInMonth, hideDaysNotInMonth) {
                          if (!isInMonth) return const Center();

                          if (isLoading) {
                            return DayIndicator(
                              day: date.day.toString(),
                              isToday: isToday,
                            );
                          }

                          final dateKey = _dateFormat.format(date);
                          final dayEntry = attendanceMap[dateKey];

                          return ManagerDayWidget(
                            key: ValueKey(dateKey),
                            date: date,
                            dayData: dayEntry?.data,
                            isToday: isToday,
                            formattedAttendanceTime:
                                dayEntry?.formattedAttendanceTime,
                            formattedDepartureTime:
                                dayEntry?.formattedDepartureTime,
                          );
                        },
                    onPageChange: (date, pageIndex) {
                      setState(() => _currentMonth = date);
                      if (widget.employeeId != null) {
                        context.read<ManagerAttendanceBloc>().add(
                          LoadManagerAttendanceEvent(
                            ManagerAttendanceParams(
                              employeeId: widget.employeeId.toString(),
                              date: date,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ManagerAttendanceSummaryBar extends StatelessWidget {
  final int totalDays;
  final int completedDays;
  final bool isLoading;

  const _ManagerAttendanceSummaryBar({
    required this.totalDays,
    required this.completedDays,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: context.colors.surface,
      border: Border(bottom: BorderSide(color: context.colors.border)),
    ),
    child: Row(
      children: [
        if (isLoading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: AppSkeletonBox(
              width: 22,
              height: 18,
              borderRadius: context.radius.xsBorder,
            ),
          )
        else
          Text(
            '$totalDays',
            style: context.typography.numeric.copyWith(
              color: context.colors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        6.pw,
        Text(
          'أيام الحضور',
          style: context.typography.labelSmall.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        16.pw,
        Container(width: 1, height: 24, color: context.colors.divider),
        16.pw,
        if (isLoading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: AppSkeletonBox(
              width: 22,
              height: 18,
              borderRadius: context.radius.xsBorder,
            ),
          )
        else
          Text(
            '$completedDays',
            style: context.typography.numeric.copyWith(
              color: context.colors.success,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        6.pw,
        Text(
          'ورديات مكتملة',
          style: context.typography.labelSmall.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    ),
  );
}

class _ManagerDayEntry {
  final ManagerAttendanceDataEntity data;
  final String? formattedAttendanceTime;
  final String? formattedDepartureTime;

  const _ManagerDayEntry({
    required this.data,
    this.formattedAttendanceTime,
    this.formattedDepartureTime,
  });
}
