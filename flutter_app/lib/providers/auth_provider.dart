import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/api.dart';

class AuthProvider extends ChangeNotifier {
  User? user;
  bool loading = true;

  bool get isLoggedIn => user != null;

  /// Pulihkan sesi dari token tersimpan
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('token');
    if (saved != null) {
      Api.token = saved;
      try {
        user = User.fromJson(await Api.get('/auth/me'));
      } on ApiException catch (e) {
        // token invalid -> hapus; jika hanya koneksi gagal, tetap diminta login ulang
        Api.token = null;
        if (e.message.contains('Token') || e.message.contains('Akun')) await prefs.remove('token');
      }
    }
    loading = false;
    notifyListeners();
  }

  Future<void> _save(dynamic data) async {
    Api.token = data['token'];
    user = User.fromJson(data['user']);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', data['token']);
    notifyListeners();
  }

  Future<void> login(String email, String password) async =>
      _save(await Api.postJson('/auth/login', {'email': email, 'password': password}));

  Future<void> register(String name, String email, String phone, String password) async =>
      _save(await Api.postJson('/auth/register',
          {'name': name, 'email': email, 'phone': phone, 'password': password}));

  Future<void> logout() async {
    Api.token = null;
    user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }
}
