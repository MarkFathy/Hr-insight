import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/features/employee_attendance/domain/entities/attendance_entity.dart';

class DayWidget extends StatelessWidget {
  final DateTime date;
  final AttendanceDataEntity? dayData;
  final String? formattedAttendanceTime;
  final String? formattedDepartureTime;

  const DayWidget({
    required this.date,
    super.key,
    this.dayData,
    this.formattedAttendanceTime,
    this.formattedDepartureTime,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;

    final attendanceTime =
        formattedAttendanceTime ??
        (dayData?.attendanceTime != null
            ? (dayData!.getAdjustedAttendanceTime() ?? dayData!.attendanceTime!)
            : null);

    final departureTime =
        formattedDepartureTime ??
        (dayData?.departureTime != null
            ? (dayData!.getAdjustedDepartureTime() ?? dayData!.departureTime!)
            : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: switch ((isToday, dayData)) {
            (true, _) => context.colors.primary.withValues(alpha: 0.2),
            (_, AttendanceDataEntity(departureTime: null)) =>
              context.colors.error.withValues(alpha: 0.2),
            _ => context.colors.surface,
          },
          child: Center(
            child: Text(
              date.day.toString(),
              style: context.typography.numeric.copyWith(
                fontSize: 13,
                fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
                color: isToday
                    ? context.colors.primary
                    : context.colors.textPrimary,
              ),
            ),
          ),
        ),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.symmetric(
                vertical: BorderSide(color: context.colors.border),
              ),
            ),
            child: dayData == null
                ? const SizedBox.shrink()
                : Column(
                    children: [
                      Expanded(
                        child: attendanceTime != null
                            ? Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                      vertical: 2,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'الحضور',
                                          style: context.typography.labelSmall,
                                        ),
                                        1.ph,
                                        _TimeBadge(
                                          formattedTime: attendanceTime,
                                          accentColor: context.colors.secondary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      Divider(
                        height: 1,
                        thickness: 0.5,
                        color: context.colors.surface,
                      ),
                      Expanded(
                        child: departureTime != null
                            ? Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                      vertical: 2,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'الإنصراف',
                                          style: context.typography.labelSmall
                                              .copyWith(
                                                color: context.colors.success,
                                              ),
                                        ),
                                        1.ph,
                                        _TimeBadge(
                                          formattedTime: departureTime,
                                          accentColor: context.colors.success,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _TimeBadge extends StatelessWidget {
  final String formattedTime;
  final Color accentColor;

  const _TimeBadge({required this.formattedTime, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    final parts = formattedTime.trim().split(' ');
    final timePart = parts.first;
    final periodPart = parts.length > 1 ? parts.last : '';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: context.radius.xsBorder,
        border: Border.all(
          color: context.colors.border.withValues(alpha: 0.5),
          width: 0.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              timePart,
              textDirection: TextDirection.ltr,
              maxLines: 1,
              softWrap: false,
              style: context.typography.labelMedium.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            if (periodPart.isNotEmpty)
              Text(
                periodPart,
                textDirection: TextDirection.ltr,
                maxLines: 1,
                softWrap: false,
                style: context.typography.caption.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 9,
                  height: 1.0,
                  letterSpacing: 0.5,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
