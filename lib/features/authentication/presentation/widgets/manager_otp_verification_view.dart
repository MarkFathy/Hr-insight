import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_button.dart';
import 'package:hr_app/core/shared/widgets/app_text_field.dart';
import 'package:hr_app/features/authentication/domain/entities/verify_params.dart';
import 'package:hr_app/features/authentication/presentation/bloc/auth_bloc.dart';

class ManagerOtpVerificationView extends StatelessWidget {
  final String email;

  const ManagerOtpVerificationView({required this.email, super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AuthBloc>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: context.radius.lgBorder,
        border: Border.all(
          color: context.colors.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'تم إرسال رمز التحقق إلى:',
            textAlign: TextAlign.center,
            style: context.typography.bodySmall.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          4.ph,
          Text(
            email,
            textAlign: TextAlign.center,
            style: context.typography.titleSmall.copyWith(
              color: context.colors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          16.ph,
          AppTextField(
            label: 'رمز التحقق (OTP)',
            controller: bloc.verificationCode,
            type: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            textInputAction: TextInputAction.done,
            padding: EdgeInsets.zero,
            prefixIcon: Icon(
              Icons.pin_rounded,
              color: context.colors.primary,
              size: 20,
            ),
          ),
          16.ph,
          BlocSelector<AuthBloc, AuthState, bool>(
            selector: (state) => state is AuthLoadingState,
            builder: (context, isLoading) => AppButton(
              title: 'تأكيد الحساب',
              margin: EdgeInsets.zero,
              isLoading: isLoading,
              onTap: () {
                if (!bloc.formKey.currentState!.validate()) {
                  return;
                }
                FocusScope.of(context).unfocus();
                bloc.add(
                  VerifyEmailEvent(
                    VerifyParams(
                      email: email,
                      otp: bloc.verificationCode.text,
                      isEmployee: false,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
