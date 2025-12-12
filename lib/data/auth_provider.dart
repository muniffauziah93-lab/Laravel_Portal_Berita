import 'package:flutter/material.dart';
import '../models/user.dart'; 
import 'auth_service.dart'; 

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService(); 
  bool _isAuthenticated = false;
  bool _isLoading = true;
  User? _user; 

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  User? get user => _user;

  AuthProvider() {
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    _user = await _authService.tryLoadUser();
    _isAuthenticated = _user != null;
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await _authService.login(email, password); 
      
      if (result['success'] == true) { 
        _user = result['user'] as User?; 
        _isAuthenticated = true;
      }
      _isLoading = false;
      notifyListeners();
      
      if (result['success'] == true) {
        return null;
      } else {
        return result['message'] as String?;
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return 'Terjadi kesalahan: ${e.toString()}';
    }
  }

  Future<String?> register(String name, String email, String password, String passwordConfirmation) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await _authService.register(name, email, password, passwordConfirmation);
      
      if (result['success'] == true) { 
        _user = result['user'] as User?;
        _isAuthenticated = true;
      }
      _isLoading = false;
      notifyListeners();
      
      if (result['success'] == true) {
        return null;
      } else {
        return result['message'] as String?;
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return 'Terjadi kesalahan: ${e.toString()}';
    }
  }

// lib/data/auth_provider.dart

// ... (properti dan method lainnya)

  void logout() async {
    // 1. Panggil service untuk mencabut token di server (opsional) dan menghapus token lokal.
    await _authService.logout(); 
    
    // 2. Perbarui status lokal
    _user = null;
    _isAuthenticated = false;
    
    // 3. Wajib: Beri tahu UI bahwa status telah berubah
    notifyListeners();
  }
}