import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_app/app/di/service_locator.dart';
import 'package:hr_app/core/constants/app_images.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_error_state.dart';
import 'package:hr_app/core/shared/widgets/app_loading.dart';
import 'package:hr_app/core/shared/widgets/app_section_header.dart';
import 'package:hr_app/core/shared/widgets/app_snack_bar.dart';
import 'package:hr_app/core/utils/connectivity_auto_restore_mixin.dart';
import 'package:hr_app/features/authentication/domain/entities/account_delete_params.dart';
import 'package:hr_app/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:hr_app/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:hr_app/features/profile/presentation/widgets/change_password_sheet.dart';
import 'package:hr_app/features/profile/presentation/widgets/more_card.dart';
import 'package:hr_app/features/profile/presentation/widgets/user_card.dart';

class ProfilePage extends StatefulWidget {
  final bool isEmployee;
  const ProfilePage({required this.isEmployee, super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

typedef ProfileScreen = ProfilePage;

class _ProfilePageState extends State<ProfilePage>
    with AutoConnectivityRestoreMixin {
  late final ProfileBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = sl<ProfileBloc>()
      ..add(GetProfileEvent(isEmployee: widget.isEmployee));
  }

  @override
  void onConnectivityRestored() {
    _bloc.add(GetProfileEvent(isEmployee: widget.isEmployee));
  }

  @override
  void dispose() {
    unawaited(_bloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEmployee = widget.isEmployee;
    final size = MediaQuery.sizeOf(context);

    return BlocProvider.value(
      value: _bloc,
      child: Builder(
        builder: (screenCtx) => Scaffold(
          body: SafeArea(
            child: RefreshIndicator(
              color: screenCtx.colors.primary,
              backgroundColor: screenCtx.colors.surface,
              onRefresh: () async {
                final bloc = screenCtx.read<ProfileBloc>()
                  ..add(GetProfileEvent(isEmployee: isEmployee));
                await bloc.stream
                    .firstWhere((s) => s is! ProfileLoadingState)
                    .timeout(
                      const Duration(seconds: 10),
                      onTimeout: () => const ProfileState.initial(),
                    );
              },
              child: BlocBuilder<ProfileBloc, ProfileState>(
                buildWhen: (prev, curr) =>
                    curr is ProfileInitialState ||
                    curr is ProfileLoadingState ||
                    curr is ProfileLoadedState ||
                    curr is ProfileErrorState,
                builder: (context, state) {
                  if (state is ProfileErrorState) {
                    return LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: AppErrorState(
                            message: state.message,
                            onRetry: () => screenCtx.read<ProfileBloc>().add(
                              GetProfileEvent(isEmployee: isEmployee),
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ResponsiveContainer(
                      child: Column(
                        children: [
                          UserCard(isEmployee: isEmployee),
                          16.ph,
                          const AppSectionHeader(
                            title: 'إعدادات الحساب',
                            icon: Icons.manage_accounts_outlined,
                          ),
                          if (isEmployee)
                            MoreCard(
                              title: 'تغيير كلمة المرور',
                              icon: Icons.lock_reset_rounded,
                              onTap: () {
                                unawaited(
                                  showModalBottomSheet<void>(
                                    context: screenCtx,
                                    isScrollControlled: true,
                                    useSafeArea: true,
                                    builder: (context) => ChangePasswordSheet(
                                      isEmployee: isEmployee,
                                    ),
                                  ),
                                );
                              },
                            ),
                          MoreCard(
                            title: 'حذف الحساب نهائياً',
                            icon: Icons.delete_forever_rounded,
                            isDestructive: true,
                            onTap: () => _showDeleteAccountDialog(screenCtx),
                          ),
                          Padding(
                            padding: EdgeInsets.only(
                              top: 32,
                              bottom: size.height * 0.08,
                            ),
                            child: Center(
                              child: Image.asset(
                                AppImages.logo,
                                height: 100,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          120.ph,
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogCtx) => BlocProvider(
          create: (_) => sl<AuthBloc>(),
          child: _DeleteAccountDialog(
            isEmployee: widget.isEmployee,
            parentContext: context,
          ),
        ),
      ),
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  final bool isEmployee;
  final BuildContext parentContext;

  const _DeleteAccountDialog({
    required this.isEmployee,
    required this.parentContext,
  });

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog>
    with AutoConnectivityRestoreMixin {
  late final TextEditingController _passwordController;
  String? _errorMessage;

  @override
  void onConnectivityRestored() {}

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<AuthBloc, AuthState>(
    listener: (context, state) {
      if (state is AccountDeletedState) {
        Navigator.pop(context);
        if (widget.parentContext.mounted) {
          AppSnackBar.showSuccess(widget.parentContext, state.message);
          Navigator.pushNamedAndRemoveUntil(
            widget.parentContext,
            '/intro',
            (route) => false,
          );
        }
      } else if (state is AuthFailureState) {
        final isUnauthenticated =
            state.error.toLowerCase().contains('unauthenticated') ||
            state.error.contains('401');

        if (isUnauthenticated) {
          Navigator.pop(context);
          if (widget.parentContext.mounted) {
            AppSnackBar.showError(
              widget.parentContext,
              'انتهت الجلسة، يرجى تسجيل الدخول مجدداً',
            );
            Navigator.pushNamedAndRemoveUntil(
              widget.parentContext,
              '/intro',
              (route) => false,
            );
          }
        } else {
          setState(() {
            _errorMessage = state.error;
          });
        }
      }
    },
    builder: (context, state) {
      final isLoading = state is AuthLoadingState;

      return AlertDialog(
        backgroundColor: context.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: context.radius.mdBorder,
          side: BorderSide(color: context.colors.error.withValues(alpha: 0.3)),
        ),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: context.colors.error,
              size: 22,
            ),
            8.pw,
            Text(
              'تأكيد حذف الحساب',
              style: context.typography.titleMedium.copyWith(
                color: context.colors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'سيؤدي هذا الإجراء إلى حذف حسابك وجميع بياناتك نهائياً دون إمكانية الاسترجاع.',
              style: context.typography.bodySmall.copyWith(
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
            12.ph,
            TextField(
              controller: _passwordController,
              obscureText: true,
              enabled: !isLoading,
              style: const TextStyle(color: Colors.white),
              onChanged: (_) {
                if (_errorMessage != null) {
                  setState(() {
                    _errorMessage = null;
                  });
                }
              },
              decoration: InputDecoration(
                labelText: 'كلمة المرور لتأكيد الحذف',
                errorText: _errorMessage,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                border: OutlineInputBorder(
                  borderRadius: context.radius.smBorder,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: isLoading ? null : () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: context.colors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: context.radius.smBorder,
              ),
            ),
            onPressed: isLoading ? null : _onDeletePressed,
            child: isLoading
                ? const AppSpinner(size: 18, color: Colors.white)
                : const Text('حذف نهائي'),
          ),
        ],
      );
    },
  );

  void _onDeletePressed() {
    final password = _passwordController.text.trim();
    if (password.isEmpty) {
      setState(() {
        _errorMessage = 'يرجى إدخال كلمة المرور';
      });
      return;
    }

    context.read<AuthBloc>().add(
      AuthEvent.deleteAccount(
        AccountDeleteParams(password: password, isEmployee: widget.isEmployee),
      ),
    );
  }
}
