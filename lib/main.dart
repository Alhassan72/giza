import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/app_dependencies.dart';
import 'core/strings/app_strings.dart';
import 'core/utils/app_theme.dart';
import 'core/widgets/server_unavailable_page.dart';
import 'features/Manager_Dashboard/presentation/pages/manager_dashboard_page.dart';
import 'features/Selection Page/presentation/pages/selection_page.dart';
import 'features/Signin/presentation/cubit/auth_cubit.dart';
import 'features/Signin/presentation/cubit/auth_state.dart';
import 'features/Signin/presentation/pages/signin_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final deps = await AppDependencies.init();
  runApp(GizaAuditApp(deps: deps));
}

class GizaAuditApp extends StatelessWidget {
  final AppDependencies deps;

  const GizaAuditApp({super.key, required this.deps});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(
        loginUseCase: deps.loginUseCase,
        authRepository: deps.authRepository,
        initialUser: deps.initialUser,
      ),
      child: MaterialApp(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.lightTheme,
        builder: (context, child) => ServerConnectionGate(
          syncService: deps.syncService,
          child: child ?? const SizedBox.shrink(),
        ),
        home: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            if (state is! AuthAuthenticated) return const SigninPage();

            void handleLogout() {
              Navigator.of(context).popUntil((route) => route.isFirst);
              context.read<AuthCubit>().logout();
            }

            if (state.user.isManager) {
              return ManagerDashboardPage(
                user: state.user,
                onLogout: handleLogout,
                deps: deps,
              );
            }

            return SelectionPage(
              user: state.user,
              onLogout: handleLogout,
              deps: deps,
            );
          },
        ),
      ),
    );
  }
}
