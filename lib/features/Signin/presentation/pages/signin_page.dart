import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../widgets/signin_footer.dart';
import '../widgets/signin_form_card.dart';
import '../widgets/signin_header_bar.dart';

class SigninPage extends StatelessWidget {
  const SigninPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          SigninHeaderBar(),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                child: SigninFormCard(),
              ),
            ),
          ),
          SigninFooter(),
        ],
      ),
    );
  }
}
