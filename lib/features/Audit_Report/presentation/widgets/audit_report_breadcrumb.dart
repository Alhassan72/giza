import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';

class AuditReportBreadcrumb extends StatelessWidget {
  final VoidCallback onBackToQuestions;
  final VoidCallback onBackToHome;

  const AuditReportBreadcrumb({
    super.key,
    required this.onBackToQuestions,
    required this.onBackToHome,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: onBackToHome,
                  child: const Text(
                    'بدء مراجعة جديدة',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const Text(
                  '  ‹  ',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                InkWell(
                  onTap: onBackToQuestions,
                  child: const Text(
                    'قائمة الأسئلة',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const Text(
                  '  ‹  ',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Text(
                  'تقرير مراجعة جودة',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryMaroon,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'تقرير مراجعة جودة',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton.icon(
              onPressed: onBackToQuestions,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('العودة لقائمة الأسئلة'),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.goldBadgeBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.goldAccent.withValues(alpha: 0.4),
                ),
              ),
              child: const Text(
                'QSE:04 / F:10',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.goldBadgeText,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
