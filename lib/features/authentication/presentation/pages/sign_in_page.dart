import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_app/app/di/service_locator.dart';
import 'package:hr_app/app/router/routing_page.dart';
import 'package:hr_app/core/constants/app_images.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_back_button.dart';
import 'package:hr_app/core/shared/widgets/app_button.dart';
import 'package:hr_app/core/shared/widgets/app_text_field.dart';
import 'package:hr_app/core/utils/connectivity_auto_restore_mixin.dart';
import 'package:hr_app/core/utils/navigation_helper.dart';
import 'package:hr_app/features/authentication/domain/entities/verify_params.dart';
import 'package:hr_app/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:hr_app/features/authentication/presentation/pages/employee_sign_up_page.dart';
import 'package:hr_app/features/authentication/presentation/pages/manager_sign_up_page.dart';
import 'package:hr_app/features/authentication/presentation/widgets/reset_password_dialog.dart';
import 'package:lottie/lottie.dart';

class SignInPage extends StatefulWidget {
  static const routeName = '/sign-in';
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

typedef SignInScreen = SignInPage;

class _SignInPageState extends State<SignInPage>
    with AutoConnectivityRestoreMixin {
  late final AuthBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = sl<AuthBloc>();
  }

  @override
  void onConnectivityRestored() {}

  @override
  void dispose() {
    unawaited(_bloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEmployee =
        (ModalRoute.of(context)?.settings.arguments as bool?) ?? false;

    return Scaffold(
      body: BlocProvider.value(
        value: _bloc,
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthSuccessState || state is EmailVerifiedState) {
              NavigationHelper.nextScreenCloseOthersNamed(
                context,
                RoutingPage.routeName,
              );
            }
          },
          child: Builder(
            builder: (context) {
              final bloc = context.read<AuthBloc>();

              return SafeArea(
                child: ResponsiveContainer(
                  maxWidth: 480,
                  alignment: Alignment.center,
                  child: Form(
                    key: bloc.formKey,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const AppBackButton(),
                              _SignInRoleBadge(isEmployee: isEmployee),
                            ],
                          ),
                          20.ph,
                          // Header info
                          Text(
                            'تسجيل الدخول',
                            style: context.typography.h1.copyWith(
                              fontWeight: FontWeight.w700,
                              color: context.colors.textPrimary,
                            ),
                          ),
                          6.ph,
                          Text(
                            isEmployee
                                ? 'أدخل بياناتك للوصول إلى بوابة الحضور والإجازات'
                                : 'أدخل بياناتك للوصول إلى لوحة تحكم المسؤول',
                            style: context.typography.bodySmall.copyWith(
                              color: context.colors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                          16.ph,
                          // Hero Animation container
                          ExcludeSemantics(
                            child: SizedBox(
                              height: 140,
                              child: Center(
                                child: LottieBuilder.asset(
                                  isEmployee
                                      ? AppImages.lemployee
                                      : AppImages.lmanager,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          16.ph,
                          BlocSelector<
                            AuthBloc,
                            AuthState,
                            ActivateAccountState?
                          >(
                            selector: (state) =>
                                state is ActivateAccountState ? state : null,
                            builder: (context, activateState) {
                              if (activateState != null) {
                                return Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: context.colors.surface,
                                    borderRadius: context.radius.lgBorder,
                                    border: Border.all(
                                      color: context.colors.primary.withValues(
                                        alpha: 0.25,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        'تم إرسال كود التحقق إلى:',
                                        textAlign: TextAlign.center,
                                        style: context.typography.bodySmall
                                            .copyWith(
                                              color:
                                                  context.colors.textSecondary,
                                            ),
                                      ),
                                      4.ph,
                                      Text(
                                        bloc.emailCtrl.text,
                                        textAlign: TextAlign.center,
                                        style: context.typography.titleSmall
                                            .copyWith(
                                              color: context.colors.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      16.ph,
                                      AppTextField(
                                        label: 'رمز التحقق (OTP)',
                                        controller: bloc.verificationCode,
                                        type: TextInputType.number,
                                        autofillHints: const [
                                          AutofillHints.oneTimeCode,
                                        ],
                                        textInputAction: TextInputAction.done,
                                        padding: EdgeInsets.zero,
                                        prefixIcon: Icon(
                                          Icons.pin_rounded,
                                          color: context.colors.primary,
                                          size: 20,
                                        ),
                                      ),
                                      16.ph,
                                      AppButton(
                                        title: 'تأكيد الحساب',
                                        margin: EdgeInsets.zero,
                                        onTap: () {
                                          bloc.add(
                                            VerifyEmailEvent(
                                              VerifyParams(
                                                email: activateState.email,
                                                isEmployee: isEmployee,
                                                otp: bloc.verificationCode.text,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              }

                              void submitSignIn() {
                                if (!bloc.formKey.currentState!.validate()) {
                                  return;
                                }
                                FocusScope.of(context).unfocus();
                                bloc.add(
                                  isEmployee
                                      ? EmployeeSignInEvent(
                                          email: bloc.emailCtrl.text.trim(),
                                          password: bloc.passwordCtrl.text,
                                        )
                                      : ManagerSignInEvent(
                                          email: bloc.emailCtrl.text.trim(),
                                          password: bloc.passwordCtrl.text,
                                        ),
                                );
                              }

                              return AutofillGroup(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    AppTextField(
                                      label: 'البريد الإلكتروني',
                                      controller: bloc.emailCtrl,
                                      isEmail: true,
                                      type: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      autofillHints: const [
                                        AutofillHints.email,
                                        AutofillHints.username,
                                      ],
                                      padding: EdgeInsets.zero,
                                      prefixIcon: Icon(
                                        Icons.email_outlined,
                                        color: context.colors.primary,
                                        size: 20,
                                      ),
                                    ),
                                    16.ph,
                                    AppTextField(
                                      label: 'كلمة المرور',
                                      controller: bloc.passwordCtrl,
                                      isPassword: true,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const [
                                        AutofillHints.password,
                                      ],
                                      onFieldSubmitted: (_) => submitSignIn(),
                                      padding: EdgeInsets.zero,
                                      prefixIcon: Icon(
                                        Icons.lock_outline_rounded,
                                        color: context.colors.primary,
                                        size: 20,
                                      ),
                                    ),
                                    4.ph,
                                    Align(
                                      alignment: AlignmentDirectional.centerEnd,
                                      child: TextButton(
                                        onPressed: () => showDialog<void>(
                                          context: context,
                                          builder: (context) =>
                                              ResetPasswordDialog(
                                                isEmployee: isEmployee,
                                              ),
                                        ),
                                        style: TextButton.styleFrom(
                                          foregroundColor:
                                              context.colors.primary,
                                          minimumSize: const Size(48, 44),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 8,
                                          ),
                                        ),
                                        child: Text(
                                          'نسيت كلمة المرور؟',
                                          style: context.typography.bodySmall
                                              .copyWith(
                                                color: context.colors.primary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ),
                                    12.ph,
                                    BlocSelector<AuthBloc, AuthState, String?>(
                                      selector: (state) =>
                                          state is AuthFailureState
                                          ? state.error
                                          : null,
                                      builder: (context, error) {
                                        if (error == null) {
                                          return const SizedBox.shrink();
                                        }
                                        return Semantics(
                                          liveRegion: true,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 12,
                                            ),
                                            margin: const EdgeInsets.only(
                                              bottom: 16,
                                            ),
                                            decoration: BoxDecoration(
                                              color: context.colors.error
                                                  .withValues(alpha: 0.14),
                                              borderRadius:
                                                  context.radius.mdBorder,
                                              border: Border.all(
                                                color: context.colors.error
                                                    .withValues(alpha: 0.4),
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                ExcludeSemantics(
                                                  child: Icon(
                                                    Icons.error_outline_rounded,
                                                    color: context.colors.error,
                                                    size: 20,
                                                  ),
                                                ),
                                                10.pw,
                                                Expanded(
                                                  child: Text(
                                                    error,
                                                    style: context
                                                        .typography
                                                        .bodySmall
                                                        .copyWith(
                                                          color: context
                                                              .colors
                                                              .error,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    BlocSelector<AuthBloc, AuthState, bool>(
                                      selector: (state) =>
                                          state is AuthLoadingState,
                                      builder: (context, isLoading) =>
                                          AppButton(
                                            title: 'تسجيل الدخول',
                                            margin: EdgeInsets.zero,
                                            isLoading: isLoading,
                                            onTap: submitSignIn,
                                          ),
                                    ),
                                    20.ph,
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'ليس لديك حساب؟',
                                          style: context.typography.bodySmall
                                              .copyWith(
                                                color: context
                                                    .colors
                                                    .textSecondary,
                                              ),
                                        ),
                                        4.pw,
                                        TextButton(
                                          onPressed: () =>
                                              NavigationHelper.nextScreenReplaceNamed(
                                                context,
                                                isEmployee
                                                    ? EmployeeSignUpPage
                                                          .routeName
                                                    : ManagerSignUpPage
                                                          .routeName,
                                              ),
                                          style: TextButton.styleFrom(
                                            foregroundColor:
                                                context.colors.primary,
                                            minimumSize: const Size(48, 44),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 8,
                                            ),
                                          ),
                                          child: Text(
                                            'سجل الآن',
                                            style: context.typography.bodySmall
                                                .copyWith(
                                                  color: context.colors.primary,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    16.ph,
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SignInRoleBadge extends StatelessWidget {
  final bool isEmployee;

  const _SignInRoleBadge({required this.isEmployee});

  @override
  Widget build(BuildContext context) {
    final label = isEmployee ? 'بوابة الموظف' : 'لوحة تحكم المسؤول';

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: context.radius.fullBorder,
          border: Border.all(color: context.colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(
                isEmployee
                    ? Icons.badge_rounded
                    : Icons.admin_panel_settings_rounded,
                color: context.colors.primary,
                size: 16,
              ),
            ),
            8.pw,
            Text(
              label,
              style: context.typography.labelMedium.copyWith(
                color: context.colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
