import 'package:flutter/material.dart';

import 'app_theme.dart';

class AppFeedback {
  AppFeedback._();

  static void showSuccess(BuildContext context, String message) {
    _show(context, message, AppColors.successGreen);
  }

  static void showError(BuildContext context, String message) {
    _show(context, message, AppColors.dangerRed);
  }

  static void showInfo(BuildContext context, String message) {
    _show(context, message, AppColors.textPrimary);
  }

  /// Shows [message] as a success or error snackbar based on [isError].
  static void showResult(
    BuildContext context, {
    required String? message,
    required bool isError,
  }) {
    if (message == null) return;
    if (isError) {
      showError(context, message);
    } else {
      showSuccess(context, message);
    }
  }

  static void _show(BuildContext context, String message, Color bg) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: bg,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
