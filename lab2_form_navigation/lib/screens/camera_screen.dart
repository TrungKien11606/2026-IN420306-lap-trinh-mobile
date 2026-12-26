import 'package:flutter/material.dart';

/// Camera tab screen shown when selecting the third BottomNavigationBar item.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  String _selectedMode = 'Phong cảnh';

  static const List<String> _modes = ['Phong cảnh', 'Chân dung', 'Ẩm thực'];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                height: 280,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF004D40), Color(0xFF00695C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF004D40).withOpacity(0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.camera_alt_rounded,
                      size: 92,
                      color: Colors.white.withOpacity(0.92),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Màn hình Camera',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Chế độ hiện tại: $_selectedMode',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 14.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final mode in _modes)
                    ChoiceChip(
                      label: Text(mode),
                      selected: _selectedMode == mode,
                      onSelected: (_) => setState(() => _selectedMode = mode),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Giao diện minh họa cho mục Camera trong thanh điều hướng BottomNavigationBar.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
