import 'package:flutter/material.dart';
import 'package:hr_app/core/shared/widgets/app_button.dart';

class ButtonIndicator extends StatelessWidget {
  const ButtonIndicator({super.key});

  @override
  Widget build(BuildContext context) =>
      const AppButton(title: 'جارى التحميل', isLoading: true, onTap: null);
}
