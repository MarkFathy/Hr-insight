import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/app_bottom_sheet_shell.dart';
import 'package:hr_app/core/shared/widgets/app_button.dart';
import 'package:hr_app/core/shared/widgets/app_text_field.dart';
import 'package:hr_app/core/utils/connectivity_auto_restore_mixin.dart';
import 'package:hr_app/core/utils/navigation_helper.dart';
import 'package:hr_app/features/manager_departments/presentation/bloc/departments_bloc.dart';

class AddDepartmentSheet extends StatefulWidget {
  final DepartmentsAndJobsBloc bloc;

  const AddDepartmentSheet({required this.bloc, super.key});

  static void show(BuildContext context, DepartmentsAndJobsBloc bloc) {
    bloc.deptNameCtrl.clear();

    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => AddDepartmentSheet(bloc: bloc),
      ),
    );
  }

  @override
  State<AddDepartmentSheet> createState() => _AddDepartmentSheetState();
}

class _AddDepartmentSheetState extends State<AddDepartmentSheet>
    with AutoConnectivityRestoreMixin {
  @override
  void onConnectivityRestored() {}

  @override
  Widget build(BuildContext context) {
    final bloc = widget.bloc;

    return AppBottomSheetShell(
      title: 'إضافة قسم جديد',
      subtitle: 'أدخل اسم القسم لإضافته إلى الهيكل المؤسسي',
      icon: Icons.corporate_fare_rounded,
      child: Form(
        key: bloc.deptFormKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'اسم القسم',
              hintText: 'مثال: الموارد البشرية، البرمجة',
              controller: bloc.deptNameCtrl,
              padding: EdgeInsets.zero,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'يرجى إدخال اسم القسم';
                }
                return null;
              },
            ),
            16.ph,
            AppButton(
              margin: EdgeInsets.zero,
              title: 'إضافة القسم',
              icon: Icons.add_rounded,
              onTap: () {
                if (!bloc.deptFormKey.currentState!.validate()) return;
                bloc.add(const AddDepartmentEvent());
                NavigationHelper.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
