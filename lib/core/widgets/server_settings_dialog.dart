import 'package:flutter/material.dart';

import '../sync/api_client.dart';
import '../sync/server_sync_service.dart';
import '../utils/app_theme.dart';

class ServerSettingsDialog extends StatefulWidget {
  final ServerSyncService syncService;

  const ServerSettingsDialog({super.key, required this.syncService});

  static Future<void> show(
    BuildContext context, {
    required ServerSyncService syncService,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => ServerSettingsDialog(syncService: syncService),
    );
  }

  @override
  State<ServerSettingsDialog> createState() => _ServerSettingsDialogState();
}

class _ServerSettingsDialogState extends State<ServerSettingsDialog> {
  final _urlCtrl = TextEditingController();
  bool _loading = true;
  bool _busy = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _loadCurrent();
  }

  Future<void> _loadCurrent() async {
    final url = await widget.syncService.getServerUrl();
    if (!mounted) return;
    setState(() {
      _urlCtrl.text = url;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveAndSync() async {
    setState(() {
      _busy = true;
      _statusMessage = null;
    });

    final url = ApiClient.normalizeBaseUrl(_urlCtrl.text);
    if (url.isEmpty) {
      setState(() {
        _busy = false;
        _isError = true;
        _statusMessage = 'يرجى إدخال عنوان السيرفر (مثال: http://127.0.0.1:8080)';
      });
      return;
    }

    final ok = await widget.syncService.testConnection(url);
    if (ok) {
      await widget.syncService.setServerUrl(url);
      await widget.syncService.syncPendingAudits();
      await widget.syncService.pullConfigFromServer();
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _isError = !ok;
      _statusMessage = ok
          ? 'تم الاتصال بالسيرفر ومزامنة البيانات بنجاح'
          : 'تعذر الاتصال بالسيرفر. تأكد من تشغيل giza_server.exe وصحة العنوان والبورت.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('إعدادات السيرفر والمزامنة'),
      content: SizedBox(
        width: 520,
        child: _loading
            ? const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'أدخل عنوان السيرفر (مثال: http://127.0.0.1:8080 للتجربة المحلية أو http://192.168.1.50:8080 على الشبكة):',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _urlCtrl,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontSize: 13),
                    decoration: const InputDecoration(
                      labelText: 'عنوان السيرفر (URL)',
                      hintText: 'http://127.0.0.1:8080',
                      isDense: true,
                    ),
                  ),
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _isError
                            ? AppColors.dangerRedBg
                            : AppColors.successGreenBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _statusMessage!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _isError
                              ? AppColors.dangerRed
                              : AppColors.successGreen,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إغلاق'),
        ),
        ElevatedButton.icon(
          onPressed: _busy ? null : _saveAndSync,
          icon: _busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.sync, size: 18),
          label: const Text('حفظ واختبار الاتصال'),
        ),
      ],
    );
  }
}
