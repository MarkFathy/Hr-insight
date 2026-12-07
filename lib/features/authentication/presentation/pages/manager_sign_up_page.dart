import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_app/app/di/service_locator.dart';
import 'package:hr_app/app/router/routing_page.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_back_button.dart';
import 'package:hr_app/core/shared/widgets/app_button.dart';
import 'package:hr_app/core/shared/widgets/app_snack_bar.dart';
import 'package:hr_app/core/shared/widgets/app_text_field.dart';
import 'package:hr_app/core/utils/connectivity_auto_restore_mixin.dart';
import 'package:hr_app/core/utils/navigation_helper.dart';
import 'package:hr_app/features/authentication/domain/entities/manager_register_params.dart';
import 'package:hr_app/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:hr_app/features/authentication/presentation/pages/sign_in_page.dart';
import 'package:hr_app/features/authentication/presentation/widgets/manager_avatar_picker.dart';
import 'package:hr_app/features/authentication/presentation/widgets/manager_otp_verification_view.dart';

class ManagerSignUpPage extends StatefulWidget {
  static const routeName = '/manager-signup';
  const ManagerSignUpPage({super.key});

  @override
  State<ManagerSignUpPage> createState() => _ManagerSignUpPageState();
}

typedef ManagerSignUpScreen = ManagerSignUpPage;

class _ManagerSignUpPageState extends State<ManagerSignUpPage>
    with AutoConnectivityRestoreMixin {
  late final AuthBloc _bloc;
  File? _selectedImage;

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

  void _handleSignUp(AuthBloc bloc) {
    if (!bloc.formKey.currentState!.validate()) {
      return;
    }
    final image = _selectedImage ?? bloc.profileImage;
    if (image == null) {
      showBar('أضف صورة شخصية أولاً', context);
      return;
    }
    FocusScope.of(context).unfocus();
    bloc.profileImage = image;
    bloc.add(
      ManagerSignUpEvent(
        params: ManagerRegisterParams(
          name: bloc.nameCtrl.text.trim(),
          email: bloc.emailCtrl.text.trim(),
          password: bloc.passwordCtrl.text,
          passwordConfirmation: bloc.confirmPasswordCtrl.text,
          companyName: bloc.companyCtrl.text.trim(),
          phone: bloc.phoneCtrl.text.trim(),
          image: image,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BlocProvider.value(
      value: _bloc,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccessState) {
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
                    child: BlocSelector<AuthBloc, AuthState, EmailVerifiedState?>(
                      selector: (state) =>
                          state is EmailVerifiedState ? state : null,
                      builder: (context, verifiedState) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [AppBackButton(), _ManagerRoleBadge()],
                          ),
                          20.ph,
                          Text(
                            verifiedState != null
                                ? 'تأكيد البريد الإلكتروني'
                                : 'إنشاء حساب',
                            style: context.typography.h1.copyWith(
                              fontWeight: FontWeight.w700,
                              color: context.colors.textPrimary,
                            ),
                          ),
                          6.ph,
                          Text(
                            verifiedState != null
                                ? 'أدخل رمز التحقق المرسل لتفعيل حساب المسؤول'
                                : 'أنشئ حساب شركتك لإدارة الموظفين ومتابعة الحضور',
                            style: context.typography.bodySmall.copyWith(
                              color: context.colors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                          20.ph,
                          if (verifiedState != null)
                            ManagerOtpVerificationView(
                              email:
                                  verifiedState.manager?.data?.manager?.email ??
                                  bloc.emailCtrl.text,
                            )
                          else
                            AutofillGroup(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Center(
                                    child: ManagerAvatarPicker(
                                      image:
                                          _selectedImage ?? bloc.profileImage,
                                      onImagePicked: (img) {
                                        setState(() {
                                          _selectedImage = img;
                                          bloc.profileImage = img;
                                        });
                                      },
                                    ),
                                  ),
                                  20.ph,
                                  AppTextField(
                                    label: 'اسم المستخدم',
                                    controller: bloc.nameCtrl,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.name],
                                    padding: EdgeInsets.zero,
                                    prefixIcon: Icon(
                                      Icons.person_outline_rounded,
                                      color: context.colors.primary,
                                      size: 20,
                                    ),
                                  ),
                                  14.ph,
                                  AppTextField(
                                    label: 'البريد الإلكتروني',
                                    controller: bloc.emailCtrl,
                                    isEmail: true,
                                    type: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    padding: EdgeInsets.zero,
                                    prefixIcon: Icon(
                                      Icons.email_outlined,
                                      color: context.colors.primary,
                                      size: 20,
                                    ),
                                  ),
                                  14.ph,
                                  AppTextField(
                                    label: 'اسم الشركة',
                                    controller: bloc.companyCtrl,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [
                                      AutofillHints.organizationName,
                                    ],
                                    padding: EdgeInsets.zero,
                                    prefixIcon: Icon(
                                      Icons.business_outlined,
                                      color: context.colors.primary,
                                      size: 20,
                                    ),
                                  ),
                                  14.ph,
                                  AppTextField(
                                    label: 'رقم الهاتف',
                                    controller: bloc.phoneCtrl,
                                    isMobile: true,
                                    type: TextInputType.phone,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [
                                      AutofillHints.telephoneNumber,
                                    ],
                                    padding: EdgeInsets.zero,
                                    prefixIcon: Icon(
                                      Icons.phone_outlined,
                                      color: context.colors.primary,
                                      size: 20,
                                    ),
                                  ),
                                  14.ph,
                                  AppTextField(
                                    label: 'كلمة المرور',
                                    controller: bloc.passwordCtrl,
                                    isPassword: true,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [
                                      AutofillHints.newPassword,
                                    ],
                                    padding: EdgeInsets.zero,
                                    prefixIcon: Icon(
                                      Icons.lock_outline_rounded,
                                      color: context.colors.primary,
                                      size: 20,
                                    ),
                                  ),
                                  14.ph,
                                  AppTextField(
                                    label: 'تأكيد كلمة المرور',
                                    controller: bloc.confirmPasswordCtrl,
                                    isPassword: true,
                                    textInputAction: TextInputAction.done,
                                    autofillHints: const [
                                      AutofillHints.newPassword,
                                    ],
                                    onFieldSubmitted: (_) =>
                                        _handleSignUp(bloc),
                                    padding: EdgeInsets.zero,
                                    prefixIcon: Icon(
                                      Icons.lock_reset_rounded,
                                      color: context.colors.primary,
                                      size: 20,
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'هذا الحقل مطلوب';
                                      }
                                      if (value != bloc.passwordCtrl.text) {
                                        return 'كلمة المرور غير متطابقة';
                                      }
                                      return null;
                                    },
                                  ),
                                  20.ph,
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
                                    builder: (context, isLoading) => AppButton(
                                      title: 'إنشاء حساب',
                                      margin: EdgeInsets.zero,
                                      isLoading: isLoading,
                                      onTap: () => _handleSignUp(bloc),
                                    ),
                                  ),
                                  16.ph,
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'لديك حساب بالفعل؟',
                                        style: context.typography.bodySmall
                                            .copyWith(
                                              color:
                                                  context.colors.textSecondary,
                                            ),
                                      ),
                                      4.pw,
                                      TextButton(
                                        onPressed: () =>
                                            NavigationHelper.nextScreenReplaceNamed(
                                              context,
                                              SignInScreen.routeName,
                                              args: false,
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
                                          'تسجيل الدخول',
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
                            ),
                        ],
                      ),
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

class _ManagerRoleBadge extends StatelessWidget {
  const _ManagerRoleBadge();

  @override
  Widget build(BuildContext context) {
    const label = 'لوحة تحكم المسؤول';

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
                Icons.admin_panel_settings_rounded,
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
