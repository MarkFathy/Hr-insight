import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_loading.dart';
import 'package:hr_app/core/shared/widgets/app_snack_bar.dart';
import 'package:hr_app/features/profile/presentation/bloc/profile_bloc.dart';

class ProfileInfoItem extends StatelessWidget {
  final String title;
  final String value;
  final bool selectable;
  const ProfileInfoItem({
    required this.title,
    required this.value,
    super.key,
    this.selectable = false,
  });

  @override
  Widget build(BuildContext context) =>
      BlocSelector<ProfileBloc, ProfileState, bool>(
        selector: (state) =>
            state is ProfileLoadingState || state is ProfileInitialState,
        builder: (context, isLoading) {
          if (isLoading) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: AppShimmer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppSkeletonBox(
                      width: 76,
                      height: 14,
                      borderRadius: context.radius.xsBorder,
                    ),
                    AppSkeletonBox(
                      width: selectable ? 88 : 108,
                      height: selectable ? 28 : 14,
                      borderRadius: selectable
                          ? context.radius.smBorder
                          : context.radius.xsBorder,
                    ),
                  ],
                ),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: context.typography.bodySmall.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                16.pw,
                if (selectable)
                  InkWell(
                    onTap: () async {
                      if (value.isNotEmpty) {
                        await Clipboard.setData(ClipboardData(text: value));
                        if (context.mounted) {
                          AppSnackBar.showSuccess(
                            context,
                            'تم نسخ كود التسجيل بنجاح',
                          );
                        }
                      }
                    },
                    borderRadius: context.radius.smBorder,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.primary.withValues(alpha: 0.12),
                        borderRadius: context.radius.smBorder,
                        border: Border.all(
                          color: context.colors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ExcludeSemantics(
                            child: Icon(
                              Icons.copy_rounded,
                              size: 14,
                              color: context.colors.primary,
                            ),
                          ),
                          6.pw,
                          Text(
                            value.isEmpty ? 'غير متوفر' : value,
                            style: context.typography.titleMedium.copyWith(
                              color: context.colors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: Text(
                      value.isEmpty ? 'غير متوفر' : value,
                      textAlign: TextAlign.end,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.typography.bodySmall.copyWith(
                        color: context.colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      );
}
