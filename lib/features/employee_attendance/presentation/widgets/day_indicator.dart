import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_loading.dart';

class DayIndicator extends StatelessWidget {
  final String day;
  final bool isToday;

  const DayIndicator({required this.day, super.key, this.isToday = false});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Material(
        color: isToday
            ? context.colors.primary.withValues(alpha: 0.2)
            : context.colors.surface,
        child: Center(
          child: Text(
            day,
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
          child: ExcludeSemantics(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const AppSkeletonBox(
                              width: 22,
                              height: 6,
                              borderRadius: BorderRadius.all(
                                Radius.circular(3),
                              ),
                            ),
                            3.ph,
                            AppSkeletonBox(
                              width: 36,
                              height: 22,
                              borderRadius: context.radius.xsBorder,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Divider(
                  height: 1,
                  thickness: 0.5,
                  color: context.colors.surface,
                ),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const AppSkeletonBox(
                              width: 22,
                              height: 6,
                              borderRadius: BorderRadius.all(
                                Radius.circular(3),
                              ),
                            ),
                            3.ph,
                            AppSkeletonBox(
                              width: 36,
                              height: 22,
                              borderRadius: context.radius.xsBorder,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
