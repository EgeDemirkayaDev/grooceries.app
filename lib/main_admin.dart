import 'package:flutter/material.dart';
import 'core/sunucu/sunucu.dart';
import 'core/sunucu/supabase_sunucu.dart';
import 'core/theme/app_theme.dart';
import 'features/admin/admin_view.dart';
import 'features/oturum/giris_view.dart';

/// Tarayıcıda çalışan admin paneli: flutter run -d chrome -t lib/main_admin.dart
void main() => baslat(
  MaterialApp(
    title: 'Grooceries Admin',
    debugShowCheckedModeBanner: false,
    theme: appTheme,
    home: const RolKapisi(gereken: Rol.admin, child: AdminView()),
  ),
);
