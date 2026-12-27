import 'package:flutter/material.dart';

import 'pages/beranda_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SispakApp());
}

class SispakApp extends StatelessWidget {
  const SispakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistem Pakar Laptop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00696D)),
        useMaterial3: true,
      ),
      home: const BerandaPage(),
    );
  }
}
