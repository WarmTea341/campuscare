// ============================================================================
// Documentation-only entry point — CampusCare splash screen.
//
// Menjalankan SplashView yang sama dengan aplikasi utama, TANPA:
//   - inisialisasi Supabase
//   - AuthController / pemulihan sesi
//   - navigasi otomatis ke Login/Home
//
// Karena AuthController tidak didaftarkan, SplashView tetap menampilkan
// kondisi "busy" (spinner berdenyut) selamanya. Cocok untuk screenshot
// dokumentasi (Gambar 14 – Halaman Splash) tanpa perlu login atau backend.
//
// Cara menjalankan dari folder root proyek (code/campuscare):
//   flutter run -t lib/main_splash.dart
//
// Tidak memerlukan env.json / --dart-define-from-file.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'views/splash_view.dart';

void main() {
  runApp(const SplashDocumentationApp());
}

class SplashDocumentationApp extends StatelessWidget {
  const SplashDocumentationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CampusCare - Splash',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: const SplashView(),
    );
  }
}
