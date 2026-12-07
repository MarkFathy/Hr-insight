import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:intl/intl.dart' as intl;

class AttendanceLiveClock extends StatefulWidget {
  final bool isCheckIn;
  final String? checkInTime;

  const AttendanceLiveClock({
    required this.isCheckIn,
    super.key,
    this.checkInTime,
  });

  @override
  State<AttendanceLiveClock> createState() => _AttendanceLiveClockState();
}

class _AttendanceLiveClockState extends State<AttendanceLiveClock> {
  late DateTime _currentTime;
  Timer? _ticker;

  static final intl.DateFormat _timeFormatter = intl.DateFormat('hh:mm:ss');
  static final intl.DateFormat _periodFormatter = intl.DateFormat('a', 'ar');
  static final intl.DateFormat _fullDateFormatter = intl.DateFormat(
    'EEEE، d MMMM yyyy',
    'ar',
  );

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _currentTime = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.typography;
    final themeColor = widget.isCheckIn ? colors.primary : colors.warning;

    final timeStr = _timeFormatter.format(_currentTime);
    final periodStr = _periodFormatter.format(_currentTime);
    final dateStr = _fullDateFormatter.format(_currentTime);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: context.radius.mdBorder,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          // Digital Time Display (LTR + tabular figures prevent per-second jitter)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  timeStr,
                  style: typography.h1.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 28,
                    letterSpacing: 1.2,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                8.pw,
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: themeColor.withValues(alpha: 0.16),
                    borderRadius: context.radius.xsBorder,
                    border: Border.all(
                      color: themeColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    periodStr,
                    style: typography.labelMedium.copyWith(
                      color: themeColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          8.ph,

          // Arabic Full Date
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.calendar_today_rounded,
                  size: 14,
                  color: colors.textSecondary,
                ),
              ),
              6.pw,
              Flexible(
                child: Text(
                  dateStr,
                  textAlign: TextAlign.center,
                  style: typography.labelMedium.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          // Additional Info for Check-out
          if (!widget.isCheckIn && widget.checkInTime != null) ...[
            12.ph,
            Divider(color: colors.divider, height: 1),
            12.ph,
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    size: 15,
                    color: colors.success,
                  ),
                ),
                6.pw,
                Text(
                  'تم تسجيل الحضور الساعة:',
                  style: typography.labelMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                6.pw,
                Text(
                  widget.checkInTime!,
                  textDirection: TextDirection.ltr,
                  style: typography.labelMedium.copyWith(
                    color: colors.success,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
