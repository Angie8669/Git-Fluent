
import 'package:flutter/material.dart';
import 'ui/theme/app_theme.dart';
import 'ui/screens/app_shell.dart';

void main() {
  runApp(const GitFluentApp());
}

class GitFluentApp extends StatelessWidget {
  const GitFluentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Git Fluent',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AppShell(),
    );
  }
}
