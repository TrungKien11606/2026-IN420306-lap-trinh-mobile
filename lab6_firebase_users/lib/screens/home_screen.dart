import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../widgets/app_status_badges.dart';
import 'change_password_screen.dart';
import 'profile_screen.dart';
import 'user_management_screen.dart';

/// Role-based dashboard enforcing live Status and Role checks from RTDB.
class HomeScreen extends StatefulWidget {
  final String uid;

  const HomeScreen({super.key, required this.uid});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Stream<UserModel?> _profileStream;

  @override
  void initState() {
    super.initState();
    _profileStream = UserService.instance.getUserStream(widget.uid);
  }

  Future<void> _signOut() async {
    await AuthService.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserModel?>(
      stream: _profileStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const StateMessageView(
            title: 'Đang tải hồ sơ...',
            message: 'Vui lòng chờ trong giây lát.',
            loading: true,
          );
        }

        if (snapshot.hasError) {
          return StateMessageView(
            title: 'Lỗi kết nối dữ liệu',
            message:
                'Không thể đọc hồ sơ từ Realtime Database:\n${snapshot.error}',
            icon: Icons.error_outline_rounded,
            iconColor: Colors.red.shade700,
            actionLabel: 'Đăng xuất',
            onAction: _signOut,
          );
        }

        final profile = snapshot.data;
        if (profile == null) {
          return StateMessageView(
            title: 'Không tìm thấy hồ sơ',
            message: 'Đang đồng bộ dữ liệu tài khoản. Nếu màn hình không đổi, '
                'hồ sơ có thể đã bị quản trị viên xóa.',
            loading: true,
            actionLabel: 'Đăng xuất',
            onAction: _signOut,
          );
        }

        // Enforce real-time lock: Blocked users cannot access any app features.
        if (profile.isBlocked) {
          return StateMessageView(
            title: 'Tài khoản đã bị khóa',
            message: 'Tài khoản "${profile.email}" hiện ở trạng thái Blocked. '
                'Vui lòng liên hệ quản trị viên để được hỗ trợ.',
            icon: Icons.block_rounded,
            iconColor: Colors.red.shade700,
            actionLabel: 'Đăng xuất',
            onAction: _signOut,
          );
        }

        return _DashboardBody(profile: profile, onSignOut: _signOut);
      },
    );
  }
}

class _DashboardBody extends StatelessWidget {
  final UserModel profile;
  final VoidCallback onSignOut;

  const _DashboardBody({required this.profile, required this.onSignOut});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(profile.isAdmin ? 'Trang chủ Admin' : 'Trang chủ User'),
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout_rounded),
            onPressed: onSignOut,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1565C0), Color(0xFF00838F)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1565C0).withOpacity(0.25),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Xin chào,',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          profile.fullName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          profile.email,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Wrap(
                            spacing: 8,
                            children: [
                              RoleBadge(role: profile.role),
                              StatusBadge(status: profile.status),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (profile.isAdmin) ...[
                    _ActionTile(
                      icon: Icons.manage_accounts_rounded,
                      color: const Color(0xFF5E35B1),
                      title: 'Quản lý người dùng (Admin)',
                      subtitle:
                          'Xem danh sách realtime, tìm kiếm, sửa, đổi role, khóa/mở khóa và xóa',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UserManagementScreen(
                            currentAdminUid: profile.id,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _ActionTile(
                    icon: Icons.person_outline_rounded,
                    color: colorScheme.primary,
                    title: 'Hồ sơ cá nhân',
                    subtitle: 'Xem thông tin và cập nhật họ tên, số điện thoại',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfileScreen(uid: profile.id),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ActionTile(
                    icon: Icons.password_rounded,
                    color: const Color(0xFF00796B),
                    title: 'Đổi mật khẩu',
                    subtitle: 'Xác thực lại và cập nhật mật khẩu mới an toàn',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChangePasswordScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ActionTile(
                    icon: Icons.logout_rounded,
                    color: Colors.red.shade700,
                    title: 'Đăng xuất',
                    subtitle: 'Thoát khỏi phiên đăng nhập hiện tại',
                    onTap: onSignOut,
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

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
