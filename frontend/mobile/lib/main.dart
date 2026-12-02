import 'package:flutter/material.dart';

import 'pages/main_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CrudMahasiswaApp());
}

/// Akar aplikasi CRUD Data Mahasiswa.
class CrudMahasiswaApp extends StatelessWidget {
  const CrudMahasiswaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Data Mahasiswa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainShell(),
    );
  }
}
