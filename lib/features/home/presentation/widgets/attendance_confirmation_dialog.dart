import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/utils/navigation_helper.dart';
import 'package:hr_app/features/employee_attendance/domain/entities/attendance_entity.dart';
import 'package:hr_app/features/home/presentation/widgets/attendance_live_clock.dart';

class AttendanceConfirmationDialog extends StatelessWidget {
  final bool isCheckIn;
  final VoidCallback onConfirm;
  final AttendanceDataEntity? todayRecord;

  const AttendanceConfirmationDialog({
    required this.isCheckIn,
    required this.onConfirm,
    super.key,
    this.todayRecord,
  });

  static Future<void> show({
    required BuildContext context,
    required bool isCheckIn,
    required VoidCallback onConfirm,
    AttendanceDataEntity? todayRecord,
  }) => showDialog<void>(
    context: context,
    builder: (ctx) => AttendanceConfirmationDialog(
      isCheckIn: isCheckIn,
      onConfirm: onConfirm,
      todayRecord: todayRecord,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.typography;

    final titleText = isCheckIn ? 'تأكيد بصمة الحضور' : 'تأكيد بصمة الإنصراف';
    final confirmText = isCheckIn ? 'تأكيد الحضور' : 'تأكيد الإنصراف';
    final actionSubtitle = isCheckIn
        ? 'تأكيد تسجيل حضورك اليومي في موقع العمل المعتمد'
        : 'تأكيد تسجيل انصرافك وانتهاء ساعات العمل اليومية';

    final themeColor = isCheckIn ? colors.primary : colors.warning;
    final actionIcon = isCheckIn ? Icons.login_rounded : Icons.logout_rounded;
    final checkInTime = todayRecord?.getAdjustedAttendanceTime();

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 400,
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: context.radius.lgBorder,
            border: Border.all(color: colors.border),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Title & Subtitle
                Text(
                  titleText,
                  textAlign: TextAlign.center,
                  style: typography.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                6.ph,
                Text(
                  actionSubtitle,
                  textAlign: TextAlign.center,
                  style: typography.bodySmall.copyWith(
                    color: colors.textSecondary,
                    height: 1.45,
                  ),
                ),
                16.ph,

                // Live Digital Clock & Date Box (Isolated rebuilds)
                AttendanceLiveClock(
                  isCheckIn: isCheckIn,
                  checkInTime: checkInTime,
                ),
                12.ph,

                // GPS Notice
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        Icons.my_location_rounded,
                        size: 14,
                        color: colors.textSecondary,
                      ),
                    ),
                    6.pw,
                    Flexible(
                      child: Text(
                        'يتم التحقق من النطاق الجغرافي للمكتب (GPS) تلقائياً',
                        textAlign: TextAlign.center,
                        style: typography.labelSmall.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                20.ph,

                // Action Buttons Row
                Row(
                  children: [
                    // Cancel Button
                    Expanded(
                      flex: 2,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: context.sizes.buttonHeight,
                        ),
                        child: OutlinedButton(
                          onPressed: () => NavigationHelper.pop(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.textPrimary,
                            side: const BorderSide(color: Color(0x24EEF0F5)),
                            shape: RoundedRectangleBorder(
                              borderRadius: context.radius.smBorder,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          child: Text(
                            'إلغاء',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: typography.labelLarge.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    12.pw,

                    // Confirm Button
                    Expanded(
                      flex: 3,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: context.sizes.buttonHeight,
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () {
                            NavigationHelper.pop(context);
                            onConfirm();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeColor,
                            foregroundColor: const Color(0xFF0B0D14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: context.radius.smBorder,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          icon: Icon(
                            actionIcon,
                            size: 18,
                            color: const Color(0xFF0B0D14),
                          ),
                          label: Text(
                            confirmText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: typography.labelLarge.copyWith(
                              color: const Color(0xFF0B0D14),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
