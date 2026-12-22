import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/entities/user_entity.dart';
import '../presentation/app_shell_cubit.dart';
import 'notifications_view.dart';

/// Notifications section shared by the auditor and manager dashboards.
class NotificationsSection extends StatelessWidget {
  final UserEntity user;
  final ValueChanged<String> onOpenAuditNumber;

  const NotificationsSection({
    super.key,
    required this.user,
    required this.onOpenAuditNumber,
  });

  @override
  Widget build(BuildContext context) {
    return NotificationsView(
      username: user.username,
      isManager: user.isManager,
      onOpenAuditNumber: onOpenAuditNumber,
      onNotificationsChanged: () =>
          context.read<AppShellCubit>().loadUnreadCount(),
    );
  }
}
