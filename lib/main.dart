import 'package:flutter/material.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const GrooceriesApp());
}

class GrooceriesApp extends StatelessWidget {
  const GrooceriesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Grooceries',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      routerConfig: goRouter,
    );
  }
}
