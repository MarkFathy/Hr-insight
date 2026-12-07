import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_loading.dart';

class ListIndicator extends StatelessWidget {
  const ListIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: context.radius.lgBorder,
          border: Border.all(color: colors.border),
        ),
        padding: const EdgeInsets.all(16),
        child: AppShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      AppSkeletonBox(
                        width: 28,
                        height: 28,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      8.pw,
                      AppSkeletonBox(
                        width: 96,
                        height: 14,
                        borderRadius: context.radius.xsBorder,
                      ),
                    ],
                  ),
                  AppSkeletonBox(
                    width: 82,
                    height: 24,
                    borderRadius: context.radius.mdBorder,
                  ),
                ],
              ),
              12.ph,
              AppSkeletonBox(height: 44, borderRadius: context.radius.mdBorder),
            ],
          ),
        ),
      ),
    );
  }
}
