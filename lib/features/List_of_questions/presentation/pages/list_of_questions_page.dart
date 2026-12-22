import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/navigation/sidebar_section.dart';
import '../../../../core/utils/responsive_helper.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../shared/entities/user_entity.dart';
import '../controllers/questions_page_actions.dart';
import '../cubit/questions_cubit.dart';
import '../cubit/questions_state.dart';
import '../widgets/questions_page_view.dart';

class ListOfQuestionsPage extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final ValueChanged<SidebarSection> onNavigateSection;
  final OpenAuditReportCallback onOpenAuditReport;

  const ListOfQuestionsPage({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onNavigateSection,
    required this.onOpenAuditReport,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    return AppShell(
      user: user,
      onLogout: onLogout,
      onNavigateSection: onNavigateSection,
      activeSection: SidebarSection.newAudit,
      useDesktopSidebar: true,
      showTopBar: false,
      child: BlocConsumer<QuestionsCubit, QuestionsState>(
        listener: QuestionsPageActions.showFeedback,
        builder: (context, state) {
          if (state is QuestionsLoading || state is QuestionsInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is QuestionsError) {
            return Center(child: Text(state.message));
          }
          return QuestionsPageView(
            user: user,
            isDesktop: isDesktop,
            loaded: state as QuestionsLoaded,
            onNavigateSection: onNavigateSection,
            onOpenAuditReport: onOpenAuditReport,
          );
        },
      ),
    );
  }
}
