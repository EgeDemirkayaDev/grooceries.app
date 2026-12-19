import 'package:flutter/material.dart';
import 'core/sunucu/sunucu.dart';
import 'core/sunucu/supabase_sunucu.dart';
import 'core/theme/app_theme.dart';
import 'features/kurye/kurye_view.dart';
import 'features/oturum/giris_view.dart';

/// Kurye uygulaması: flutter run -t lib/main_kurye.dart
void main() => baslat(
  MaterialApp(
    title: 'Grooceries Kurye',
    debugShowCheckedModeBanner: false,
    theme: appTheme,
    home: const RolKapisi(gereken: Rol.kurye, child: KuryeView()),
  ),
);
