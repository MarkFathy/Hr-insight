import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_app/app/di/service_locator.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_bottom_sheet_shell.dart';
import 'package:hr_app/core/shared/widgets/app_button.dart';
import 'package:hr_app/core/shared/widgets/app_snack_bar.dart';
import 'package:hr_app/core/shared/widgets/app_text_field.dart';
import 'package:hr_app/core/utils/connectivity_auto_restore_mixin.dart';
import 'package:hr_app/features/authentication/presentation/bloc/auth_bloc.dart';

class ChangePasswordSheet extends StatefulWidget {
  const ChangePasswordSheet({required this.isEmployee, super.key});
  final bool isEmployee;

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet>
    with AutoConnectivityRestoreMixin {
  late final AuthBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = sl<AuthBloc>()..add(const AutoLoginEvent());
  }

  @override
  void onConnectivityRestored() {}

  @override
  void dispose() {
    unawaited(_bloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _bloc,
    child: BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is PasswordChangedState) {
          Navigator.pop(context);
          AppSnackBar.showSuccess(context, state.message);
        }
      },
      builder: (context, state) {
        final bloc = context.read<AuthBloc>();
        final isLoading = state is AuthLoadingState;

        return AppBottomSheetShell(
          title: 'تغيير كلمة المرور',
          subtitle: 'أدخل كلمة المرور الحالية والجديدة',
          icon: Icons.lock_reset_rounded,
          child: Form(
            key: bloc.formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'كلمة المرور الحالية',
                  controller: bloc.oldPassword,
                  isPassword: true,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال كلمة المرور الحالية';
                    }
                    return null;
                  },
                ),
                8.ph,
                AppTextField(
                  label: 'كلمة المرور الجديدة',
                  controller: bloc.passwordCtrl,
                  isPassword: true,
                  prefixIcon: const Icon(Icons.key_rounded),
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'كلمة المرور يجب ألا تقل عن 6 أحرف';
                    }
                    return null;
                  },
                ),
                8.ph,
                AppTextField(
                  label: 'تأكيد كلمة المرور الجديدة',
                  controller: bloc.confirmPasswordCtrl,
                  isPassword: true,
                  prefixIcon: const Icon(Icons.check_circle_outline_rounded),
                  validator: (value) {
                    if (value != bloc.passwordCtrl.text) {
                      return 'كلمة المرور غير متطابقة';
                    }
                    return null;
                  },
                ),
                if (state is AuthFailureState) ...[
                  12.ph,
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.colors.error.withValues(alpha: 0.12),
                      borderRadius: context.radius.smBorder,
                      border: Border.all(
                        color: context.colors.error.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      state.error,
                      style: context.typography.bodySmall.copyWith(
                        color: context.colors.error,
                      ),
                    ),
                  ),
                ],
                16.ph,
                AppButton(
                  margin: EdgeInsets.zero,
                  title: 'تأكيد تغيير كلمة المرور',
                  isLoading: isLoading,
                  icon: Icons.check_rounded,
                  onTap: () {
                    if (!bloc.formKey.currentState!.validate()) {
                      return;
                    }
                    bloc.add(
                      AuthEvent.changePassword(isEmployee: widget.isEmployee),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
