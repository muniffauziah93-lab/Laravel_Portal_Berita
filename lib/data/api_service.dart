import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

// Ganti dengan IP lokal Anda jika menggunakan HP fisik
const String localIpAddress = '192.168.1.8'; 
const String emulatorAddress = '10.0.2.2'; 
const String apiPort = '8000'; 

String get baseUrl {
  if (kDebugMode && Platform.isAndroid) {
    if (localIpAddress == '127.0.0.1' || localIpAddress == 'localhost') {
         return 'http://$emulatorAddress:$apiPort/api';
    }
  }
  return 'http://$localIpAddress:$apiPort/api';
}


class ApiService {
  String? _token;

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('authToken');
  }

  Future<Map<String, String>> getHeaders({bool useAuth = true}) async {
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (useAuth) {
      if (_token == null) {
          await loadToken();
      }
      if (_token != null) {
        headers['Authorization'] = 'Bearer $_token';
      }
    }
    return headers;
  }

  String? get token => _token;
  
  void setToken(String token) {
    _token = token;
  }
  
  void clearToken() {
    _token = null;
  }

  Future<void> clearTokenAsync() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('authToken');
  }

  Future<http.Response> get(String endpoint, {bool useAuth = true}) async {
    final uri = Uri.parse('$baseUrl/$endpoint');
    try {
        return await http.get(uri, headers: await getHeaders(useAuth: useAuth));
    } on SocketException {
        throw Exception('Gagal terkoneksi ke server. Pastikan API Laravel berjalan dan Base URL ($baseUrl) benar.');
    }
  }

  Future<http.Response> post(String endpoint, Object body, {bool useAuth = true}) async {
    final uri = Uri.parse('$baseUrl/$endpoint');
    try {
        return await http.post(uri, headers: await getHeaders(useAuth: useAuth), body: body);
    } on SocketException {
        throw Exception('Gagal terkoneksi ke server. Pastikan API Laravel berjalan dan Base URL ($baseUrl) benar.');
    }
  }
}