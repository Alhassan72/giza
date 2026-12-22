import 'package:flutter/material.dart';

import '../sync/review_workflow_models.dart';
import '../sync/review_workflow_service.dart';
import '../utils/app_theme.dart';
import 'notification_card.dart';

class NotificationsView extends StatefulWidget {
  final String username;
  final bool isManager;
  final ValueChanged<String> onOpenAuditNumber;
  final VoidCallback? onNotificationsChanged;

  const NotificationsView({
    super.key,
    required this.username,
    required this.isManager,
    required this.onOpenAuditNumber,
    this.onNotificationsChanged,
  });

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  List<AppNotification> _items = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await ReviewWorkflowService.instance.loadNotifications(
      username: widget.username,
      isManager: widget.isManager,
    );
    if (mounted) {
      setState(() {
        _items = list;
        _loading = false;
      });
    }
  }

  Future<void> _markAllRead() async {
    await ReviewWorkflowService.instance.markAllAsRead(
      username: widget.username,
      isManager: widget.isManager,
    );
    await _load();
    widget.onNotificationsChanged?.call();
  }

  Future<void> _onTapNotification(AppNotification notif) async {
    if (!notif.isRead && notif.id != null) {
      await ReviewWorkflowService.instance.markAsRead(notif.id!);
      widget.onNotificationsChanged?.call();
    }
    if (notif.auditNumber.isNotEmpty) {
      widget.onOpenAuditNumber(notif.auditNumber);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'الإشعارات',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Wrap(
                    spacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _load,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('تحديث'),
                      ),
                      if (_items.any((n) => !n.isRead))
                        ElevatedButton.icon(
                          onPressed: _markAllRead,
                          icon: const Icon(Icons.done_all, size: 18),
                          label: const Text('تحديد الكل كمقروء'),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _items.isEmpty
                    ? _emptyState()
                    : ListView.separated(
                        itemCount: _items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          final n = _items[index];
                          return NotificationCard(
                            notification: n,
                            onTap: () => _onTapNotification(n),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(
        child: Text(
          'لا توجد إشعارات حتى الآن.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
