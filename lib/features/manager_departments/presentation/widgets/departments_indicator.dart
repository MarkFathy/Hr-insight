import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_loading.dart';

class DepartmentsIndicator extends StatelessWidget {
  const DepartmentsIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: context.radius.lgBorder,
        border: Border.all(color: colors.border),
      ),
      child: AppShimmer(
        child: Row(
          children: [
            const AppSkeletonBox.circle(size: 42),
            12.pw,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppSkeletonBox(
                    width: 120,
                    height: 14,
                    borderRadius: context.radius.xsBorder,
                  ),
                  8.ph,
                  AppSkeletonBox(
                    width: 60,
                    height: 10,
                    borderRadius: context.radius.xsBorder,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
