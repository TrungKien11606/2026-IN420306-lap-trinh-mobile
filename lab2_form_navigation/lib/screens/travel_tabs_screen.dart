import 'package:flutter/material.dart';

/// Travel transport tabs using DefaultTabController, TabBar, and TabBarView.
/// Supports both tapping tabs and swiping horizontally between views.
class TravelTabsScreen extends StatelessWidget {
  const TravelTabsScreen({super.key});

  static const List<_TransportItem> _transports = [
    _TransportItem(
      label: 'Ô tô',
      icon: Icons.directions_car_rounded,
      subtitle: 'Di chuyển linh hoạt, thoải mái trên các cung đường dài.',
      color: Color(0xFF00796B),
    ),
    _TransportItem(
      label: 'Tàu hỏa',
      icon: Icons.train_rounded,
      subtitle: 'Ngắm cảnh dọc đất nước với hành trình êm ái và an toàn.',
      color: Color(0xFF0277BD),
    ),
    _TransportItem(
      label: 'Xe đạp',
      icon: Icons.pedal_bike_rounded,
      subtitle: 'Khám phá phố phường xanh sạch, thân thiện môi trường.',
      color: Color(0xFFEF6C00),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _transports.length,
      child: Column(
        children: [
          Container(
            color: Theme.of(context).colorScheme.surface,
            child: TabBar(
              indicatorWeight: 3,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700),
              tabs: [
                for (final item in _transports)
                  Tab(
                    icon: Icon(item.icon),
                    text: item.label,
                  ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final item in _transports) _TransportView(item: item),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransportItem {
  final String label;
  final IconData icon;
  final String subtitle;
  final Color color;

  const _TransportItem({
    required this.label,
    required this.icon,
    required this.subtitle,
    required this.color,
  });
}

class _TransportView extends StatelessWidget {
  final _TransportItem item;

  const _TransportView({required this.item});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            elevation: 0,
            color: item.color.withOpacity(0.08),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
              side: BorderSide(color: item.color.withOpacity(0.22)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: item.color.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(
                      item.icon,
                      size: 110,
                      color: item.color,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: item.color,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.45,
                      color: Color(0xFF37474F),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.swipe_rounded, size: 18, color: item.color),
                        const SizedBox(width: 8),
                        const Flexible(
                          child: Text(
                            'Nhấn tab hoặc vuốt ngang để đổi phương tiện',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ],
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
