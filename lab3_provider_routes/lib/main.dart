import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/container_dimension_controller.dart';
import 'screens/page1.dart';
import 'screens/page2.dart';
import 'screens/page3.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ContainerDimensionController(),
      child: const ProviderRoutesApp(),
    ),
  );
}

class ProviderRoutesApp extends StatelessWidget {
  const ProviderRoutesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 3 - Provider & Named Routes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF673AB7),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const Page1(),
        '/second': (_) => const Page2(),
        '/third': (_) => const Page3(),
      },
    );
  }
}
