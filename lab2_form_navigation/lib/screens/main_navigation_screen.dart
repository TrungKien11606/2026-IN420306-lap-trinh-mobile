import 'package:flutter/material.dart';

import 'camera_screen.dart';
import 'travel_tabs_screen.dart';
import 'user_form_screen.dart';

/// Main Scaffold combining AppBar, Drawer, IndexedStack body, and
/// BottomNavigationBar (Home, Search, Camera).
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  static const String appName = 'TravelMate';
  static const String studentName = 'Trung Kiên';
  static const String studentEmail = 'trungkien.sv@dthu.edu.vn';

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  String _selectedDrawerLabel = 'Hộp thư';

  static const List<Widget> _screens = [
    UserFormScreen(),
    TravelTabsScreen(),
    CameraScreen(),
  ];

  static const List<_DrawerItem> _drawerItems = [
    _DrawerItem(label: 'Hộp thư', icon: Icons.inbox_rounded),
    _DrawerItem(label: 'Chính', icon: Icons.mark_email_read_rounded),
    _DrawerItem(label: 'Mạng xã hội', icon: Icons.groups_rounded),
    _DrawerItem(label: 'Khuyến mãi', icon: Icons.local_offer_rounded),
  ];

  void _onDrawerItemTap(_DrawerItem item) {
    setState(() => _selectedDrawerLabel = item.label);
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Đã chọn mục: ${item.label}')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              MainNavigationScreen.appName,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'SV: ${MainNavigationScreen.studentName}',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w400),
            ),
          ],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF00695C), Color(0xFF26A69A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              accountName: Text(
                MainNavigationScreen.studentName,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text(MainNavigationScreen.studentEmail),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person_rounded,
                  size: 40,
                  color: Color(0xFF00695C),
                ),
              ),
            ),
            for (final item in _drawerItems)
              ListTile(
                leading: Icon(item.icon),
                title: Text(item.label),
                selected: _selectedDrawerLabel == item.label,
                onTap: () => _onDrawerItemTap(item),
              ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt_rounded),
            label: 'Camera',
          ),
        ],
      ),
    );
  }
}

class _DrawerItem {
  final String label;
  final IconData icon;

  const _DrawerItem({required this.label, required this.icon});
}
