import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/user_service.dart';
import '../utils/ui_helpers.dart';
import '../widgets/app_status_badges.dart';
import 'edit_user_screen.dart';

enum _UserMenuAction { view, edit, toggleRole, toggleStatus, delete }

/// Admin-only real-time user management screen powered by StreamBuilder.
class UserManagementScreen extends StatefulWidget {
  final String currentAdminUid;

  const UserManagementScreen({super.key, required this.currentAdminUid});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final UserService _userService = UserService.instance;
  late final Stream<UserModel?> _selfStream;
  late final Stream<List<UserModel>> _usersStream;

  String _searchQuery = '';
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _selfStream = _userService.getUserStream(widget.currentAdminUid);
    _usersStream = _userService.getAllUsersStream();
  }

  Future<void> _executeAction(
    Future<void> Function() task,
    String successMessage,
  ) async {
    try {
      await task();
      if (!mounted) return;
      showAppSnackBar(context, successMessage, isSuccess: true);
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, 'Thao tác thất bại: $error', isError: true);
    }
  }

  void _showUserDetailDialog(UserModel user) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(user.fullName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailRow(label: 'UID', value: user.id),
            _DetailRow(label: 'Email', value: user.email),
            _DetailRow(label: 'Điện thoại', value: user.phone),
            _DetailRow(label: 'Vai trò', value: user.role),
            _DetailRow(label: 'Trạng thái', value: user.status),
            _DetailRow(label: 'Ngày tạo', value: user.formattedCreatedAt),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAction(_UserMenuAction action, UserModel user) async {
    switch (action) {
      case _UserMenuAction.view:
        _showUserDetailDialog(user);
      case _UserMenuAction.edit:
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EditUserScreen(
              targetUser: user,
              currentAdminUid: widget.currentAdminUid,
            ),
          ),
        );
      case _UserMenuAction.toggleRole:
        final nextRole = user.isAdmin ? UserRole.user : UserRole.admin;
        final confirmed = await showConfirmationDialog(
          context,
          title: 'Đổi vai trò',
          content: 'Chuyển vai trò của "${user.fullName}" sang $nextRole?',
          confirmText: 'Xác nhận',
        );
        if (!confirmed) return;
        await _executeAction(
          () => _userService.updateUserRole(user.id, nextRole),
          'Đã đổi vai trò "${user.fullName}" thành $nextRole.',
        );
      case _UserMenuAction.toggleStatus:
        final nextStatus =
            user.isBlocked ? UserStatus.active : UserStatus.blocked;
        final actionText = user.isBlocked ? 'Mở khóa' : 'Khóa';
        final confirmed = await showConfirmationDialog(
          context,
          title: '$actionText tài khoản',
          content: user.isBlocked
              ? 'Mở khóa tài khoản "${user.fullName}"?'
              : 'Khóa tài khoản "${user.fullName}" (Status = Blocked)?\n\n'
                  'Lưu ý: Ứng dụng sẽ chặn truy cập theo thời gian thực dựa trên '
                  'trạng thái RTDB. Để vô hiệu hóa hẳn trên Firebase Auth cần '
                  'sử dụng Cloud Functions / Admin SDK phía máy chủ.',
          confirmText: actionText,
          destructive: !user.isBlocked,
        );
        if (!confirmed) return;
        await _executeAction(
          () => _userService.updateUserStatus(user.id, nextStatus),
          user.isBlocked
              ? 'Đã mở khóa "${user.fullName}".'
              : 'Đã khóa "${user.fullName}".',
        );
      case _UserMenuAction.delete:
        final confirmed = await showConfirmationDialog(
          context,
          title: 'Xóa người dùng',
          content: 'Xóa hồ sơ "${user.fullName}" khỏi Realtime Database?\n\n'
              'Lưu ý: Tài khoản Firebase Authentication chỉ có thể xóa an toàn '
              'qua backend có quyền Admin SDK / Cloud Functions.',
          confirmText: 'Xóa',
          destructive: true,
        );
        if (!confirmed) return;
        await _executeAction(
          () => _userService.deleteUser(user.id),
          'Đã xóa hồ sơ "${user.fullName}".',
        );
    }
  }

  List<UserModel> _applyFilters(List<UserModel> users) {
    return users.where((user) {
      final matchesFilter = switch (_selectedFilter) {
        'Admin' => user.isAdmin,
        'User' => !user.isAdmin,
        'Blocked' => user.isBlocked,
        _ => true,
      };
      if (!matchesFilter) return false;

      if (_searchQuery.isEmpty) return true;
      return user.fullName.toLowerCase().contains(_searchQuery) ||
          user.email.toLowerCase().contains(_searchQuery) ||
          user.phone.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    // Re-check Admin role and Active status in real time to prevent unauthorized access.
    return StreamBuilder<UserModel?>(
      stream: _selfStream,
      builder: (context, selfSnapshot) {
        if (selfSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final selfProfile = selfSnapshot.data;
        if (selfProfile == null ||
            !selfProfile.isAdmin ||
            selfProfile.isBlocked) {
          return StateMessageView(
            title: 'Không có quyền truy cập',
            message:
                'Màn hình này chỉ dành cho tài khoản Admin đang hoạt động.',
            icon: Icons.lock_person_rounded,
            iconColor: Colors.red.shade700,
            actionLabel: 'Quay lại',
            onAction: () => Navigator.pop(context),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Quản trị người dùng'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Tìm theo tên, email hoặc số điện thoại...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _searchQuery = ''),
                          )
                        : null,
                  ),
                  onChanged: (value) => setState(
                    () => _searchQuery = value.trim().toLowerCase(),
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final filter in const [
                      'All',
                      'Admin',
                      'User',
                      'Blocked'
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          onSelected: (_) =>
                              setState(() => _selectedFilter = filter),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: StreamBuilder<List<UserModel>>(
                  stream: _usersStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Lỗi đọc dữ liệu người dùng:\n${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      );
                    }

                    final allUsers = snapshot.data ?? [];
                    final filteredUsers = _applyFilters(allUsers);

                    if (filteredUsers.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.group_off_rounded,
                                size: 64,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                allUsers.isEmpty
                                    ? 'Chưa có người dùng nào trong hệ thống.'
                                    : 'Không có người dùng phù hợp bộ lọc.',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = filteredUsers[index];
                        final isSelf = user.id == widget.currentAdminUid;
                        return _AdminUserCard(
                          user: user,
                          isSelf: isSelf,
                          onTap: () => _showUserDetailDialog(user),
                          onMenuAction: (action) => _handleAction(action, user),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AdminUserCard extends StatelessWidget {
  final UserModel user;
  final bool isSelf;
  final VoidCallback onTap;
  final ValueChanged<_UserMenuAction> onMenuAction;

  const _AdminUserCard({
    required this.user,
    required this.isSelf,
    required this.onTap,
    required this.onMenuAction,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: user.isBlocked
              ? Colors.red.shade100
              : colorScheme.primaryContainer,
          child: Icon(
            user.isBlocked
                ? Icons.block_rounded
                : (user.isAdmin
                    ? Icons.admin_panel_settings_rounded
                    : Icons.person_rounded),
            color: user.isBlocked
                ? Colors.red.shade700
                : colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          isSelf ? '${user.fullName} (Bạn)' : user.fullName,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            decoration: user.isBlocked ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(user.email),
            if (user.phone.isNotEmpty) Text(user.phone),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                RoleBadge(role: user.role),
                StatusBadge(status: user.status),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<_UserMenuAction>(
          onSelected: onMenuAction,
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: _UserMenuAction.view,
              child: ListTile(
                dense: true,
                leading: Icon(Icons.visibility_outlined),
                title: Text('Xem chi tiết'),
              ),
            ),
            const PopupMenuItem(
              value: _UserMenuAction.edit,
              child: ListTile(
                dense: true,
                leading: Icon(Icons.edit_outlined),
                title: Text('Chỉnh sửa'),
              ),
            ),
            if (!isSelf) ...[
              PopupMenuItem(
                value: _UserMenuAction.toggleRole,
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.swap_horiz_rounded),
                  title: Text(
                    user.isAdmin ? 'Chuyển thành User' : 'Chuyển thành Admin',
                  ),
                ),
              ),
              PopupMenuItem(
                value: _UserMenuAction.toggleStatus,
                child: ListTile(
                  dense: true,
                  leading: Icon(
                    user.isBlocked
                        ? Icons.lock_open_rounded
                        : Icons.lock_rounded,
                  ),
                  title: Text(user.isBlocked ? 'Mở khóa' : 'Khóa tài khoản'),
                ),
              ),
              const PopupMenuItem(
                value: _UserMenuAction.delete,
                child: ListTile(
                  dense: true,
                  leading: Icon(Icons.delete_outline, color: Colors.red),
                  title: Text('Xóa hồ sơ', style: TextStyle(color: Colors.red)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value.isEmpty ? '—' : value)),
        ],
      ),
    );
  }
}
