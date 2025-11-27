import 'package:flutter/material.dart';
import 'package:latihan_responsi/services/session_service.dart';
import 'package:latihan_responsi/views/dashboard_view.dart'; // Pastikan path import sesuai

class AuthController {
  final SessionService _sessionService = SessionService();

  // Logika Login
  Future<void> login(BuildContext context, String username, String password) async {
    // Validasi sederhana (Hardcoded sesuai soal)
    if (username == 'budi' && password == '123') {
      // 1. Simpan sesi lewat Service
      await _sessionService.saveUser(username);

      // 2. Arahkan ke halaman Dashboard
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardView()),
        );
      }
    } else {
      // Jika gagal
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username atau Password salah!')),
      );
    }
  }

  // Logika Logout
  Future<void> logout(BuildContext context, Widget loginPage) async {
    await _sessionService.clearSession();
    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => loginPage),
      );
    }
  }

  // Cek Login saat aplikasi baru dibuka (Auto Login)
  Future<void> checkLoginStatus(BuildContext context) async {
    bool isLogin = await _sessionService.isLoggedIn();
    if (isLogin) {
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardView()),
        );
      }
    }
  }
}