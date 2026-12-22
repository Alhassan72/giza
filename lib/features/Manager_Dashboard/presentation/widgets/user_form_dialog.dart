import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/entities/user_entity.dart';
import '../cubit/manager_dashboard_cubit.dart';

class UserFormDialog extends StatefulWidget {
  final UserEntity? existingUser;

  const UserFormDialog({super.key, this.existingUser});

  static Future<UserEntity?> show(
    BuildContext context, {
    UserEntity? existingUser,
  }) {
    final cubit = context.read<ManagerDashboardCubit>();
    return showDialog<UserEntity?>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: UserFormDialog(existingUser: existingUser),
      ),
    );
  }

  @override
  State<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<UserFormDialog> {
  late final TextEditingController _fullNameCtrl;
  late final TextEditingController _usernameCtrl;
  final _passwordCtrl = TextEditingController();
  late final TextEditingController _titleCtrl;
  late String _role;

  bool get _isEdit => widget.existingUser != null;

  @override
  void initState() {
    super.initState();
    final u = widget.existingUser;
    _fullNameCtrl = TextEditingController(text: u?.fullName ?? '');
    _usernameCtrl = TextEditingController(text: u?.username ?? '');
    _titleCtrl = TextEditingController(text: u?.title ?? 'مراجع داخلي');
    _role = u?.role ?? 'auditor';
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_fullNameCtrl.text.trim().isEmpty ||
        _usernameCtrl.text.trim().isEmpty) {
      return;
    }
    if (!_isEdit && _passwordCtrl.text.trim().isEmpty) return;

    final cubit = context.read<ManagerDashboardCubit>();
    if (_isEdit) {
      final u = widget.existingUser!;
      await cubit.updateUser(
        id: u.id,
        username: _usernameCtrl.text,
        newPassword: _passwordCtrl.text,
        fullName: _fullNameCtrl.text,
        role: _role,
        title: _titleCtrl.text,
      );
      if (mounted) {
        Navigator.of(context).pop(
          UserEntity(
            id: u.id,
            username: _usernameCtrl.text.trim(),
            fullName: _fullNameCtrl.text.trim(),
            role: _role,
            title: _titleCtrl.text.trim(),
          ),
        );
      }
    } else {
      await cubit.addUser(
        username: _usernameCtrl.text,
        password: _passwordCtrl.text,
        fullName: _fullNameCtrl.text,
        role: _role,
        title: _titleCtrl.text,
      );
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEdit ? 'تعديل بيانات المستخدم' : 'إضافة مستخدم جديد'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _fullNameCtrl,
              decoration: const InputDecoration(
                labelText: 'الاسم الكامل',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _usernameCtrl,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'اسم المستخدم (للدخول)',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordCtrl,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: _isEdit
                    ? 'كلمة المرور الجديدة (اتركها فارغة بدون تغيير)'
                    : 'كلمة المرور',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'المسمى الوظيفي',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _role,
              decoration: const InputDecoration(
                labelText: 'الصلاحية',
                isDense: true,
              ),
              items: const [
                DropdownMenuItem(value: 'auditor', child: Text('مراجع')),
                DropdownMenuItem(value: 'manager', child: Text('مدير')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _role = v);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(onPressed: _submit, child: const Text('حفظ ومزامنة')),
      ],
    );
  }
}
