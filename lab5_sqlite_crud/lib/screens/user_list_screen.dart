import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/user_model.dart';
import '../services/database_service.dart';
import '../widgets/user_card.dart';
import '../widgets/user_form_sheet.dart';

/// Main screen displaying SQLite user list with full Create/Read/Update/Delete.
class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final DatabaseService _databaseService = DatabaseService.instance;
  final Uuid _uuid = const Uuid();
  late Future<List<UserModel>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = _databaseService.getUsers();
  }

  void _refreshList() {
    setState(() {
      _usersFuture = _databaseService.getUsers();
    });
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red.shade700 : null,
        ),
      );
  }

  Future<void> _addUser() async {
    final values = await showUserFormSheet(context);
    if (values == null) return;

    try {
      final newUser = UserModel(
        id: _uuid.v4(),
        name: values.name,
        email: values.email,
        age: values.age,
      );
      await _databaseService.insertUser(newUser);
      if (!mounted) return;
      _refreshList();
      _showSnack('Đã thêm "${values.name}" thành công.');
    } catch (error) {
      if (!mounted) return;
      _showSnack('Không thể thêm người dùng: $error', isError: true);
    }
  }

  Future<void> _editUser(UserModel user) async {
    final values = await showUserFormSheet(context, existingUser: user);
    if (values == null) return;

    try {
      final updated = user.copyWith(
        name: values.name,
        email: values.email,
        age: values.age,
      );
      await _databaseService.editUser(updated);
      if (!mounted) return;
      _refreshList();
      _showSnack('Đã cập nhật "${values.name}".');
    } catch (error) {
      if (!mounted) return;
      _showSnack('Không thể cập nhật người dùng: $error', isError: true);
    }
  }

  Future<void> _confirmAndDelete(UserModel user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
        title: const Text('Xác nhận xóa'),
        content: Text(
          'Bạn có chắc chắn muốn xóa người dùng "${user.name}" khỏi SQLite?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _databaseService.deleteUser(user.id);
      if (!mounted) return;
      _refreshList();
      _showSnack('Đã xóa "${user.name}".');
    } catch (error) {
      if (!mounted) return;
      _showSnack('Không thể xóa người dùng: $error', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Quản lý người dùng • SQLite',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Làm mới danh sách',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refreshList,
          ),
        ],
      ),
      body: FutureBuilder<List<UserModel>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.red, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'Lỗi tải dữ liệu SQLite:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _refreshList,
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            );
          }

          final users = snapshot.data ?? [];
          if (users.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.people_outline_rounded,
                      size: 72,
                      color: colorScheme.outline,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Chưa có người dùng nào',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Nhấn nút + bên dưới để thêm người dùng mới vào users.db',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withOpacity(0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Tổng số bản ghi đã lưu: ${users.length}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return UserCard(
                      user: user,
                      onEdit: () => _editUser(user),
                      onDelete: () => _confirmAndDelete(user),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addUser,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Thêm'),
      ),
    );
  }
}
