import 'dart:convert';
import '../models/user.dart'; 
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart'; 
import 'package:flutter/foundation.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<User?> tryLoadUser() async {
    await _apiService.loadToken(); 
    if (_apiService.token == null) return null;
    
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('currentUser');
    
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }
  
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _apiService.post(
      'login',
      jsonEncode({'email': email, 'password': password}),
      useAuth: false,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final token = data['access_token']; 
      
      // FIX: Cek null sebelum type casting
      if (token == null) {
          return {'success': false, 'message': 'Login gagal: Token tidak ditemukan di respons server.'};
      }

      final user = User.fromJson(data['user']);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('authToken', token.toString()); 
      await prefs.setString('currentUser', jsonEncode(user.toJson()));
      
      _apiService.setToken(token.toString());

      return {'success': true, 'user': user};
    } else {
      // FIX: Penanganan error yang aman
      String errorMessage = 'Login gagal. Silakan coba lagi.';
      if (data['message'] != null) {
          errorMessage = data['message'].toString();
      } 
      return {'success': false, 'message': errorMessage};
    }
  }

  Future<Map<String, dynamic>> register(String name, String email, String password, String passwordConfirmation) async {
    final response = await _apiService.post(
      'register',
      jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation
      }),
      useAuth: false,
    );

    final data = jsonDecode(response.body);
    
    if (response.statusCode == 201) { 
      final token = data['access_token'];

      // FIX: Cek null sebelum type casting
      if (token == null) {
          return {'success': false, 'message': 'Pendaftaran sukses, tapi token gagal dibuat.'};
      }
      
      final user = User.fromJson(data['user']);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('authToken', token.toString());
      await prefs.setString('currentUser', jsonEncode(user.toJson()));
      
      _apiService.setToken(token.toString());

      return {'success': true, 'user': user};
    } else {
      // FIX: Penanganan error yang aman
      String errorMessage = 'Pendaftaran gagal';
      
      if (data['message'] != null) {
          errorMessage = data['message'].toString();
      } 
      
      // Ambil pesan error validasi (422)
      if (response.statusCode == 422 && data['errors'] != null && data['errors'] is Map) {
          var errorsMap = data['errors'] as Map<String, dynamic>;
          if(errorsMap.isNotEmpty) {
            // Ambil pesan error pertama dari field pertama
            errorMessage = errorsMap.values.first.first.toString(); 
          }
      }
      return {'success': false, 'message': errorMessage};
    }
  }

// lib/data/auth_service.dart

// ... (properti dan method lainnya)

Future<void> logout() async {
    // 1. Coba cabut token di API
    try {
      // Panggil API logout (misal ke /api/logout)
      await _apiService.post('logout', {}, useAuth: true); 
    } catch (e) {
      // Jika koneksi gagal, lanjutkan membersihkan lokal.
      debugPrint('Logout API call failed: $e'); 
    }
    
    // 2. Hapus token di ApiService dan SharedPreferences (Lokal)
    _apiService.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('currentUser');
  }
}