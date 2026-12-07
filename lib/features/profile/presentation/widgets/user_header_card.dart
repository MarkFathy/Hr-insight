import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_loading.dart';
import 'package:hr_app/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:hr_app/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:hr_app/features/profile/presentation/widgets/logout_confirmation_dialog.dart';
import 'package:hr_app/features/profile/presentation/widgets/profile_image_dialog.dart';

/// Top profile header displaying the user's avatar, name, role badge, and logout trigger.
class UserHeaderCard extends StatelessWidget {
  final bool isEmployee;

  const UserHeaderCard({required this.isEmployee, super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<ProfileBloc, ProfileState>(
    buildWhen: (prev, curr) =>
        curr is ProfileInitialState ||
        curr is ProfileLoadingState ||
        curr is ProfileLoadedState ||
        curr is ProfileErrorState,
    builder: (context, state) {
      final isLoading =
          state is ProfileLoadingState || state is ProfileInitialState;

      final imageUrl = isEmployee
          ? (state is ProfileLoadedState
                ? (state.employeeProfile?.data?.image.toValidImageUrl ?? '')
                : '')
          : (state is ProfileLoadedState
                ? (state.managerProfile?.data?.image.toValidImageUrl ?? '')
                : '');

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Material(
          color: context.colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: context.radius.lgBorder,
            side: BorderSide(color: context.colors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Avatar
                if (isLoading)
                  const AppShimmer(child: AppSkeletonBox.circle(size: 60))
                else
                  Semantics(
                    button: imageUrl.isNotEmpty,
                    label: imageUrl.isNotEmpty
                        ? 'عرض الصورة الشخصية'
                        : 'الصورة الشخصية',
                    child: GestureDetector(
                      onTap: imageUrl.isNotEmpty
                          ? () => ProfileImageDialog.show(context, imageUrl)
                          : null,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.colors.surfaceContainer,
                          border: Border.all(
                            color: context.colors.border,
                            width: 1.5,
                          ),
                        ),
                        child: ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: imageUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => ColoredBox(
                              color: context.colors.surfaceContainer,
                              child: Icon(
                                Icons.person_2_outlined,
                                color: context.colors.textSecondary,
                              ),
                            ),
                            errorWidget: (context, url, error) => ColoredBox(
                              color: context.colors.surfaceContainer,
                              child: Icon(
                                Icons.person_2_outlined,
                                color: context.colors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                14.pw,
                // Name & Role / Company
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isLoading)
                        AppShimmer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppSkeletonBox(
                                width: 128,
                                height: 16,
                                borderRadius: context.radius.xsBorder,
                              ),
                              6.ph,
                              AppSkeletonBox(
                                width: 164,
                                height: 12,
                                borderRadius: context.radius.xsBorder,
                              ),
                              8.ph,
                              AppSkeletonBox(
                                width: 56,
                                height: 20,
                                borderRadius: context.radius.xsBorder,
                              ),
                            ],
                          ),
                        )
                      else if (isEmployee && state is ProfileLoadedState) ...[
                        Text(
                          state.employeeProfile?.data?.name ?? '',
                          style: context.typography.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: context.colors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        4.ph,
                        Text(
                          state.employeeProfile?.data?.email ?? '',
                          style: context.typography.bodySmall.copyWith(
                            color: context.colors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        6.ph,
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.primary.withValues(
                              alpha: 0.15,
                            ),
                            borderRadius: context.radius.xsBorder,
                          ),
                          child: Text(
                            'موظف',
                            style: context.typography.labelSmall.copyWith(
                              color: context.colors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ] else if (!isEmployee &&
                          state is ProfileLoadedState) ...[
                        Text(
                          state.managerProfile?.data?.name ?? 'المدير العام',
                          style: context.typography.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: context.colors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        4.ph,
                        Text(
                          'شركة: ${state.managerProfile?.data?.company ?? ''}',
                          style: context.typography.bodySmall.copyWith(
                            color: context.colors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        6.ph,
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.info.withValues(alpha: 0.15),
                            borderRadius: context.radius.xsBorder,
                          ),
                          child: Text(
                            'مسؤول النظام',
                            style: context.typography.labelSmall.copyWith(
                              color: context.colors.info,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // Logout Button
                IconButton(
                  tooltip: 'تسجيل الخروج',
                  style: IconButton.styleFrom(
                    backgroundColor: context.colors.error.withValues(
                      alpha: 0.12,
                    ),
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsets.all(10),
                  ),
                  onPressed: () {
                    final authBloc = context.read<AuthBloc>();
                    unawaited(
                      LogoutConfirmationDialog.show(
                        context,
                        onConfirm: () => authBloc.add(const SignOutEvent()),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.logout_rounded,
                    color: context.colors.error,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
