import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hồ sơ cá nhân',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const ProfilePage(),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  // Link ảnh trên Imgur (nếu hiện ngược thì hoán đổi 2 dòng này)
  static const String avatarUrl = 'https://i.imgur.com/wzlpbgD.jpeg';
  static const String logoUrl = 'https://i.imgur.com/t8XChW9.jpeg';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF1FB),
      appBar: AppBar(
        title: const Text(
          'Hồ sơ cá nhân',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w300),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFFBF9FF),
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          // Container làm khung bao ngoài lớn
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            decoration: BoxDecoration(
              color: Colors.white, // màu nền
              borderRadius: BorderRadius.circular(28), // bo tròn 4 góc
              boxShadow: const [
                // bóng đổ mờ mịn
                BoxShadow(
                  color: Color(0x303F51B5),
                  blurRadius: 30,
                  spreadRadius: 2,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            // Padding căn lề trong
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Ảnh đại diện dạng tròn bằng Image.network
                  ClipOval(
                    child: Image.network(
                      avatarUrl,
                      width: 104,
                      height: 104,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const SizedBox(
                          width: 104,
                          height: 104,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 104,
                        height: 104,
                        color: const Color(0xFFE0E4F5),
                        child: const Icon(Icons.person,
                            size: 56, color: Color(0xFF4350A8)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Họ tên
                  const Text(
                    'Đặng Phạm Trung Kiên',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E2260),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Khoa
                  const Text(
                    'Khoa Công nghệ và Kỹ thuật',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      color: Color(0xFF4350A8),
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Divider(thickness: 1, color: Color(0xFFCCCCCC)),
                  const SizedBox(height: 16),

                  // Logo trường
                  Image.network(
                    logoUrl,
                    width: 80,
                    height: 80,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const SizedBox(
                        width: 80,
                        height: 80,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.school,
                      size: 64,
                      color: Color(0xFF4350A8),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Tên trường
                  const Text(
                    'Trường Đại học Đồng Tháp',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Môn học
                  const Text(
                    'Lập trình ứng dụng thiết bị mobile',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey,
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