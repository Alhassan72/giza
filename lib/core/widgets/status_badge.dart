import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Small coloured pill used for positive/negative statuses.
class StatusBadge extends StatelessWidget {
  final String label;
  final bool positive;
  final double horizontalPadding;

  const StatusBadge({
    super.key,
    required this.label,
    required this.positive,
    this.horizontalPadding = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 4),
      decoration: BoxDecoration(
        color: positive ? AppColors.successGreenBg : AppColors.goldBadgeBg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: positive ? AppColors.successGreen : AppColors.goldBadgeText,
        ),
      ),
    );
  }
}
