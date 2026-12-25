import 'dart:async';

import 'package:flutter/material.dart';

import '../sync/api_client.dart';
import '../sync/server_sync_service.dart';
import '../utils/app_theme.dart';

/// Full-screen gate placed in `MaterialApp.builder` so it covers all routes
/// (including pushed pages) whenever the server is offline, while keeping the
/// underlying widget tree and navigation state completely preserved.
class ServerConnectionGate extends StatefulWidget {
  final ServerSyncService syncService;
  final Widget child;

  const ServerConnectionGate({
    super.key,
    required this.syncService,
    required this.child,
  });

  @override
  State<ServerConnectionGate> createState() => _ServerConnectionGateState();
}

class _ServerConnectionGateState extends State<ServerConnectionGate> {
  bool _initialCheck = true;
  bool _retrying = false;
  Timer? _autoRetryTimer;

  @override
  void initState() {
    super.initState();
    ApiClient.instance.isServerOffline.addListener(_onConnectivityChanged);
    _checkConnection(isInitial: true);
  }

  @override
  void dispose() {
    ApiClient.instance.isServerOffline.removeListener(_onConnectivityChanged);
    _autoRetryTimer?.cancel();
    super.dispose();
  }

  void _onConnectivityChanged() {
    if (ApiClient.instance.isServerOffline.value) {
      _autoRetryTimer ??= Timer.periodic(
        const Duration(seconds: 5),
        (_) => widget.syncService.testConnection(),
      );
    } else {
      _autoRetryTimer?.cancel();
      _autoRetryTimer = null;
    }
  }

  Future<void> _checkConnection({bool isInitial = false}) async {
    setState(() {
      if (isInitial) {
        _initialCheck = true;
      } else {
        _retrying = true;
      }
    });

    await widget.syncService.testConnection();
    if (!mounted) return;

    setState(() {
      _initialCheck = false;
      _retrying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ApiClient.instance.isServerOffline,
      builder: (context, offline, child) {
        final showOverlay = _initialCheck || offline;
        return Stack(
          children: [
            Offstage(offstage: _initialCheck, child: child!),
            if (showOverlay)
              Positioned.fill(
                child: _OfflineScreen(
                  checking: _initialCheck || _retrying,
                  onRetry: () => _checkConnection(),
                ),
              ),
          ],
        );
      },
      child: widget.child,
    );
  }
}

class _OfflineScreen extends StatelessWidget {
  final bool checking;
  final VoidCallback onRetry;

  const _OfflineScreen({required this.checking, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Card(
            margin: const EdgeInsets.all(24),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: checking
                  ? const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          color: AppColors.primaryMaroon,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'جاري التحقق من الاتصال بالسيرفر...',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.cloud_off_rounded,
                          size: 56,
                          color: AppColors.dangerRed,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'السيرفر غير متصل',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'لا يمكن استخدام التطبيق حالياً لأن الاتصال بالسيرفر غير متاح.\nعند عودة الاتصال ستعود تلقائياً إلى نفس الصفحة التي كنت عليها.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: onRetry,
                          icon: const Icon(Icons.refresh),
                          label: const Text('إعادة المحاولة'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
