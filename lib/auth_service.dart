
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _usersKey = 'glowcare_users';
  static const String _currentUserKey = 'glowcare_current_user';

  // Mengambil daftar akun
  static Future<List<Map<String, dynamic>>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_usersKey);

    if (data == null) return [];

    final decoded = jsonDecode(data) as List;
    return decoded
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // Mendaftarkan akun baru
  static Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final users = await _getUsers();

    final cleanEmail = email.trim().toLowerCase();

    if (name.trim().isEmpty ||
        cleanEmail.isEmpty ||
        password.isEmpty) {
      return 'Semua kolom wajib diisi.';
    }

    if (password.length < 6) {
      return 'Password minimal 6 karakter.';
    }

    final exists = users.any(
          (user) => user['email'] == cleanEmail,
    );

    if (exists) {
      return 'Email sudah terdaftar.';
    }

    users.add({
      'name': name.trim(),
      'email': cleanEmail,
      'password': password,
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));

    return null;
  }

  // Login pengguna
  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    final users = await _getUsers();

    final cleanEmail = email.trim().toLowerCase();

    final index = users.indexWhere(
          (user) =>
      user['email'] == cleanEmail &&
          user['password'] == password,
    );

    if (index == -1) {
      return 'Email atau password salah.';
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _currentUserKey,
      jsonEncode({
        'name': users[index]['name'],
        'email': users[index]['email'],
      }),
    );

    return null;
  }

  // Mengambil pengguna yang sedang login
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_currentUserKey);

    if (data == null) return null;

    return Map<String, dynamic>.from(jsonDecode(data));
  }

  // Logout
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  // Mengecek status login
  static Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }
}
