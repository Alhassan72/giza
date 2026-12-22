import 'package:flutter/material.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_theme.dart';

/// Copyright strip shown at the bottom of the sign-in page.
class SigninFooter extends StatelessWidget {
  const SigninFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: const Text(
        AppStrings.copyright,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
      ),
    );
  }
}
