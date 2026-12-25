import 'package:flutter/material.dart';
import 'models/api_service.dart';
import 'views/home_shell.dart';

void main() {
  runApp(const CampusLostFoundApp());
}

class CampusLostFoundApp extends StatelessWidget {
  const CampusLostFoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: ApiService.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0A2463),
        useMaterial3: true,
      ),
      home: const HomeShell(),
    );
  }
}
