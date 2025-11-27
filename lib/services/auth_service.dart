import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const String _keyUsername = 'username';
  static const String _keyIsLogin = 'isLogin';

  // Simpan data sesi saat login berhasil
  Future<void> saveUser(String username) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, username);
    await prefs.setBool(_keyIsLogin, true);
  }

  // Ambil username yang sedang login
  Future<String?> getUsername() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }

  // Cek apakah user sudah login atau belum
  Future<bool> isLoggedIn() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    // Default false jika belum ada data
    return prefs.getBool(_keyIsLogin) ?? false;
  }

  // Hapus sesi (Logout)
  Future<void> clearSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}