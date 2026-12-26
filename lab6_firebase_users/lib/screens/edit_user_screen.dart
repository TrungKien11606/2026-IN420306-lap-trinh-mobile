import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/user_service.dart';
import '../utils/ui_helpers.dart';
import '../utils/validators.dart';

/// Admin screen for editing another user's profile, role, and status.
class EditUserScreen extends StatefulWidget {
  final UserModel targetUser;
  final String currentAdminUid;

  const EditUserScreen({
    super.key,
    required this.targetUser,
    required this.currentAdminUid,
  });

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late String _role;
  late String _status;
  bool _isSaving = false;

  bool get _isSelf => widget.targetUser.id == widget.currentAdminUid;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.targetUser.fullName);
    _phoneController = TextEditingController(text: widget.targetUser.phone);
    _role = widget.targetUser.role;
    _status = widget.targetUser.status;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final service = UserService.instance;
      await service.updateUser(
        uid: widget.targetUser.id,
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
      );
      if (!_isSelf && _role != widget.targetUser.role) {
        await service.updateUserRole(widget.targetUser.id, _role);
      }
      if (!_isSelf && _status != widget.targetUser.status) {
        await service.updateUserStatus(widget.targetUser.id, _status);
      }

      if (!mounted) return;
      showAppSnackBar(
        context,
        'Đã cập nhật thông tin cho "${_nameController.text.trim()}".',
        isSuccess: true,
      );
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, 'Không thể lưu thay đổi: $error', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chỉnh sửa người dùng'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          initialValue: widget.targetUser.email,
                          enabled: false,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Họ và tên',
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => validateRequired(v, 'họ và tên'),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Số điện thoại',
                            prefixIcon: Icon(Icons.phone_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: validatePhone,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          value: _role,
                          decoration: const InputDecoration(
                            labelText: 'Vai trò (Role)',
                            prefixIcon: Icon(Icons.admin_panel_settings),
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: UserRole.user,
                              child: Text('User'),
                            ),
                            DropdownMenuItem(
                              value: UserRole.admin,
                              child: Text('Admin'),
                            ),
                          ],
                          onChanged: _isSelf
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() => _role = value);
                                  }
                                },
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          value: _status,
                          decoration: const InputDecoration(
                            labelText: 'Trạng thái (Status)',
                            prefixIcon: Icon(Icons.verified_user_outlined),
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: UserStatus.active,
                              child: Text('Active (Đang hoạt động)'),
                            ),
                            DropdownMenuItem(
                              value: UserStatus.blocked,
                              child: Text('Blocked (Bị khóa)'),
                            ),
                          ],
                          onChanged: _isSelf
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() => _status = value);
                                  }
                                },
                        ),
                        if (_isSelf) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Bạn không thể tự thay đổi Role hoặc tự khóa chính mình.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        FilledButton.icon(
                          onPressed: _isSaving ? null : _saveChanges,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          icon: const Icon(Icons.save_rounded),
                          label: _isSaving
                              ? const Text('Đang lưu...')
                              : const Text('Lưu cập nhật'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
