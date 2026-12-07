import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hr_app/core/constants/app_images.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_back_button.dart';
import 'package:hr_app/core/shared/widgets/app_button.dart';
import 'package:hr_app/core/utils/connectivity_auto_restore_mixin.dart';
import 'package:hr_app/core/utils/navigation_helper.dart';
import 'package:hr_app/features/authentication/presentation/pages/employee_sign_up_page.dart';
import 'package:hr_app/features/authentication/presentation/pages/manager_sign_up_page.dart';
import 'package:hr_app/features/authentication/presentation/pages/sign_in_page.dart';

class RoleIntroView extends StatefulWidget {
  final bool isManager;

  const RoleIntroView({required this.isManager, super.key});

  @override
  State<RoleIntroView> createState() => _RoleIntroViewState();
}

class _RoleIntroViewState extends State<RoleIntroView>
    with AutoConnectivityRestoreMixin {
  late Image centerImage;

  @override
  void onConnectivityRestored() {}

  @override
  void initState() {
    super.initState();
    centerImage = Image.asset(
      widget.isManager
          ? AppImages.managerIntroCenter
          : AppImages.employeeIntroCenter,
      fit: BoxFit.contain,
    );
  }

  @override
  void didChangeDependencies() {
    unawaited(precacheImage(centerImage.image, context));
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ResponsiveContainer(
        maxWidth: 520,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const AppBackButton(),
                        _RoleBadge(isManager: widget.isManager),
                      ],
                    ),
                    const Spacer(),
                    ExcludeSemantics(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxHeight: 260,
                            maxWidth: 280,
                          ),
                          child: ShaderMask(
                            shaderCallback: (bounds) => const RadialGradient(
                              radius: 0.55,
                              colors: [
                                Colors.white,
                                Colors.white,
                                Colors.transparent,
                              ],
                              stops: [0.0, 0.72, 1.0],
                            ).createShader(bounds),
                            blendMode: BlendMode.dstIn,
                            child: centerImage,
                          ),
                        ),
                      ),
                    ),
                    24.ph,
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 360),
                        child: Column(
                          children: [
                            Text(
                              widget.isManager
                                  ? 'إدارة ذكية وشاملة'
                                  : 'مرحباً بك مجدداً',
                              textAlign: TextAlign.center,
                              style: context.typography.h1.copyWith(
                                fontWeight: FontWeight.w700,
                                color: context.colors.textPrimary,
                              ),
                            ),
                            10.ph,
                            Text(
                              widget.isManager
                                  ? 'منظومة متكاملة لمتابعة الحضور، إدارة المكاتب، والاعتمادات بكل سهولة ودقة.'
                                  : 'سجل حضورك اليومي بنقرة واحدة وتابع رصيد إجازاتك وساعات عملك في أي وقت.',
                              textAlign: TextAlign.center,
                              style: context.typography.body.copyWith(
                                color: context.colors.textSecondary,
                                height: 1.55,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    24.ph,
                    AppButton(
                      title: 'تسجيل الدخول',
                      margin: EdgeInsets.zero,
                      onTap: () => NavigationHelper.nextScreenNamed<void>(
                        context,
                        SignInPage.routeName,
                        args: !widget.isManager,
                      ),
                    ),
                    12.ph,
                    AppButton(
                      outlined: true,
                      title: 'إنشاء حساب جديد',
                      margin: EdgeInsets.zero,
                      onTap: () => NavigationHelper.nextScreenNamed<void>(
                        context,
                        widget.isManager
                            ? ManagerSignUpPage.routeName
                            : EmployeeSignUpPage.routeName,
                      ),
                    ),
                    12.ph,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _RoleBadge extends StatelessWidget {
  final bool isManager;

  const _RoleBadge({required this.isManager});

  @override
  Widget build(BuildContext context) {
    final label = isManager ? 'لوحة تحكم المسؤول' : 'بوابة الموظف';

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
                isManager
                    ? Icons.admin_panel_settings_rounded
                    : Icons.badge_rounded,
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
