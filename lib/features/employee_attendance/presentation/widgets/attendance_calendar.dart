import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_back_button.dart';
import 'package:hr_app/core/shared/widgets/app_error_state.dart';
import 'package:hr_app/core/shared/widgets/app_loading.dart';
import 'package:hr_app/core/utils/connectivity_auto_restore_mixin.dart';
import 'package:hr_app/features/employee_attendance/domain/entities/attendance_entity.dart';
import 'package:hr_app/features/employee_attendance/presentation/bloc/attendance_bloc.dart';
import 'package:hr_app/features/employee_attendance/presentation/widgets/day_indicator.dart';
import 'package:hr_app/features/employee_attendance/presentation/widgets/day_widget.dart';
import 'package:intl/intl.dart';

class AttendanceCalendar extends StatefulWidget {
  const AttendanceCalendar({super.key});

  @override
  State<AttendanceCalendar> createState() => _AttendanceCalendarState();
}

class _AttendanceCalendarState extends State<AttendanceCalendar>
    with AutoConnectivityRestoreMixin {
  DateTime _signatureMonth = DateTime.now();
  late final EventController _eventController;

  static final DateFormat _dayDateFormat = DateFormat('yyyy-MM-dd');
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
    if (mounted) {
      context.read<AttendanceBloc>().add(const GetAttendanceEvent());
    }
  }

  @override
  void dispose() {
    _eventController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('الحضور الشهري'),
      leading: const AppBackButton(),
      centerTitle: true,
      actions: [
        BlocSelector<AttendanceBloc, AttendanceState, bool>(
          selector: (state) =>
              state is AttendanceLoadingState ||
              state is AttendanceInitialState,
          builder: (context, isLoading) => IconButton(
            icon: isLoading
                ? const AppSpinner(size: 18)
                : const Icon(Icons.refresh),
            tooltip: isLoading ? 'جاري تحميل البيانات' : 'تحديث البيانات',
            onPressed: isLoading
                ? null
                : () => context.read<AttendanceBloc>().add(
                    const GetAttendanceEvent(),
                  ),
          ),
        ),
      ],
    ),
    body: BlocBuilder<AttendanceBloc, AttendanceState>(
      buildWhen: (prev, curr) =>
          curr is AttendanceInitialState ||
          curr is AttendanceLoadingState ||
          curr is AttendanceLoadedState ||
          curr is AttendanceErrorState,
      builder: (context, state) {
        final isLoading =
            state is AttendanceLoadingState || state is AttendanceInitialState;
        if (state is AttendanceErrorState) {
          return RefreshIndicator(
            color: context.colors.primary,
            backgroundColor: context.colors.surface,
            onRefresh: () async {
              final bloc = context.read<AttendanceBloc>()
                ..add(const GetAttendanceEvent());
              await bloc.stream
                  .firstWhere(
                    (s) =>
                        s is AttendanceLoadedState || s is AttendanceErrorState,
                  )
                  .timeout(
                    const Duration(seconds: 15),
                    onTimeout: () => const AttendanceState.initial(),
                  );
            },
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: AppErrorState(
                    message: state.message,
                    onRetry: () => context.read<AttendanceBloc>().add(
                      const GetAttendanceEvent(),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        // Index attendance data into a map with pre-formatted times for O(1) cell lookups
        final attendanceMap = <String, _AttendanceDayEntry>{};
        if (state is AttendanceLoadedState && state.attendance.data != null) {
          for (final record in state.attendance.data!) {
            if (record.date != null) {
              final attTime =
                  record.getAdjustedAttendanceTime() ?? record.attendanceTime;
              final depTime =
                  record.getAdjustedDepartureTime() ?? record.departureTime;

              final existing = attendanceMap[record.date!];
              if (existing == null) {
                attendanceMap[record.date!] = _AttendanceDayEntry(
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
                attendanceMap[record.date!] = _AttendanceDayEntry(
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

        final monthPrefix = DateFormat('yyyy-MM').format(_signatureMonth);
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

        return AppShimmerScope(
          isLoading: isLoading,
          child: Column(
            children: [
              _AttendanceSummaryBar(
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
                    initialMonth: _signatureMonth,
                    useAvailableVerticalSpace: true,
                    hideDaysNotInMonth: true,
                    pagePhysics: const NeverScrollableScrollPhysics(),
                    pageViewPhysics: const PageScrollPhysics(),
                    safeAreaOption: const SafeAreaOption(top: false),
                  ),
                  monthViewThemeSettings: MonthViewThemeSettings(
                    headerStyle: HeaderStyle(
                      leftIconConfig: IconDataConfig(
                        color: context.colors.textSecondary,
                        size: 20,
                      ),
                      rightIconConfig: IconDataConfig(
                        color: context.colors.textSecondary,
                        size: 20,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        border: Border(
                          bottom: BorderSide(color: context.colors.border),
                        ),
                      ),
                      headerTextStyle: context.typography.titleMedium.copyWith(
                        color: context.colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  monthViewBuilders: MonthViewBuilders(
                    weekDayBuilder: (day) => Material(
                      color: context.colors.surfaceContainer,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            _weekDays[day % _weekDays.length],
                            style: context.typography.labelSmall.copyWith(
                              color: context.colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    cellBuilder:
                        (date, events, isToday, isInMonth, hideDaysNotInMonth) {
                          if (!isInMonth) return const SizedBox.shrink();

                          if (isLoading) {
                            return DayIndicator(
                              day: date.day.toString(),
                              isToday: isToday,
                            );
                          }

                          final dateKey = _dayDateFormat.format(date);
                          final dayEntry = attendanceMap[dateKey];

                          return DayWidget(
                            date: date,
                            dayData: dayEntry?.data,
                            formattedAttendanceTime:
                                dayEntry?.formattedAttendanceTime,
                            formattedDepartureTime:
                                dayEntry?.formattedDepartureTime,
                          );
                        },
                    onPageChange: (date, pageIndex) {
                      setState(() => _signatureMonth = date);
                    },
                    onCellTap: (events, date) {},
                    onEventTap: (event, date) {},
                    onDateLongPress: (date) {},
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _AttendanceSummaryBar extends StatelessWidget {
  final int totalDays;
  final int completedDays;
  final bool isLoading;

  const _AttendanceSummaryBar({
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
        _SummaryMetric(
          label: 'أيام الحضور',
          value: '$totalDays',
          color: context.colors.primary,
          isLoading: isLoading,
        ),
        16.pw,
        Container(width: 1, height: 24, color: context.colors.divider),
        16.pw,
        _SummaryMetric(
          label: 'ورديات مكتملة',
          value: '$completedDays',
          color: context.colors.success,
          isLoading: isLoading,
        ),
        const Spacer(),
        _LegendDot(label: 'اليوم', color: context.colors.primary),
        12.pw,
        _LegendDot(label: 'ناقص', color: context.colors.error),
      ],
    ),
  );
}

class _SummaryMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isLoading;

  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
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
          value,
          style: context.typography.numeric.copyWith(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      6.pw,
      Text(
        label,
        style: context.typography.labelSmall.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    ],
  );
}

class _LegendDot extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendDot({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      4.pw,
      Text(
        label,
        style: context.typography.labelSmall.copyWith(
          color: context.colors.textTertiary,
        ),
      ),
    ],
  );
}

class _AttendanceDayEntry {
  final AttendanceDataEntity data;
  final String? formattedAttendanceTime;
  final String? formattedDepartureTime;

  const _AttendanceDayEntry({
    required this.data,
    this.formattedAttendanceTime,
    this.formattedDepartureTime,
  });
}
