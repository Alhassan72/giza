import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

class GizaLogo extends StatelessWidget {
  final double size;
  final bool showSubtext;

  const GizaLogo({super.key, this.size = 44, this.showSubtext = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      padding: EdgeInsets.all(size * 0.1),
      child: Image.asset('assets/images/giza_logo.png', fit: BoxFit.contain),
    );
  }
}
