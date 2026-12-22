import 'package:flutter/material.dart';

import '../strings/app_strings.dart';
import '../utils/app_theme.dart';
import 'giza_logo.dart';

/// Shared fixed (read-only) form header card used across Checklist, Audit Report, and CAR.
class FormHeaderCard extends StatelessWidget {
  final String title;
  final String formCode;
  final String formDate;
  final String formRetention;
  final void Function({
    required String formCode,
    required String formDate,
    required String formRetention,
  })?
  onChanged;

  const FormHeaderCard({
    super.key,
    required this.title,
    required this.formCode,
    required this.formDate,
    required this.formRetention,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderStrong),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 140,
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: AppColors.borderStrong)),
              ),
              child: const Center(child: GizaLogo(size: 56)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      AppStrings.companyName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.primaryMaroon,
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      AppStrings.integratedSystemsFull,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: 230,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(
                  right: BorderSide(color: AppColors.borderStrong),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _infoRow(
                    'كود النموذج:',
                    formCode,
                    highlight: true,
                    ltr: true,
                  ),
                  const SizedBox(height: 7),
                  _infoRow('تاريخ الإصدار:', formDate, ltr: true),
                  const SizedBox(height: 7),
                  _infoRow('مدة الحفظ:', formRetention),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    bool highlight = false,
    bool ltr = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            value,
            textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: highlight
                  ? AppColors.primaryMaroon
                  : AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
