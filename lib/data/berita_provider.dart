import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/berita.dart';      
import '../models/komentar.dart';     
import 'api_service.dart';

class BeritaProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService(); 
  List<Berita> _beritaList = [];
  Berita? _currentBeritaDetail;
  bool _isLoadingList = false;
  bool _isLoadingDetail = false;

  List<Berita> get beritaList => _beritaList;
  Berita? get currentBeritaDetail => _currentBeritaDetail;
  bool get isLoadingList => _isLoadingList;
  bool get isLoadingDetail => _isLoadingDetail;

  Future<void> fetchBerita() async {
    _isLoadingList = true;
    notifyListeners();
    try {
      final response = await _apiService.get('news', useAuth: false); 
      
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List dataList = [];

        if (decoded is List) {
          dataList = decoded;
        } else if (decoded is Map<String, dynamic>) {
          if (decoded['data'] is List) {
            dataList = decoded['data'];
          } else if (decoded['news'] is List) {
            dataList = decoded['news'];
          } else if (decoded['items'] is List) {
            dataList = decoded['items'];
          } else {
            // Unexpected structure, log for debugging
            debugPrint('Unexpected news response structure: ${response.body}');
          }
        } else {
          debugPrint('Could not decode news response as list or map: ${response.body}');
        }

        _beritaList = dataList.map((item) => Berita.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        debugPrint('Failed to load news: ${response.statusCode} ${response.body}');
        throw Exception('Gagal memuat berita: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching news: $e');
    } finally {
      _isLoadingList = false;
      notifyListeners();
    }
  }

  Future<void> fetchBeritaDetail(int beritaId) async {
    _currentBeritaDetail = null; 
    _isLoadingDetail = true;
    notifyListeners();
    try {
      final response = await _apiService.get('news/$beritaId', useAuth: false); 
      
      if (response.statusCode == 200) {
        _currentBeritaDetail = Berita.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Gagal memuat detail berita: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error fetching news detail: $e');
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<void> addKomentar(int beritaId, String content) async {
    final body = jsonEncode({'content': content});
    final response = await _apiService.post('news/$beritaId/comments', body, useAuth: true);

    if (response.statusCode == 201) { 
      final data = jsonDecode(response.body);
      final newKomentar = Komentar.fromJson(data['comment']);
      
      if (_currentBeritaDetail != null && _currentBeritaDetail!.id == beritaId) {
        final updatedKomentar = List<Komentar>.from(_currentBeritaDetail!.komentar ?? [])
          ..insert(0, newKomentar); 
        
        _currentBeritaDetail = Berita(
          id: _currentBeritaDetail!.id,
          title: _currentBeritaDetail!.title,
          content: _currentBeritaDetail!.content,
          imageUrl: _currentBeritaDetail!.imageUrl,
          createdAt: _currentBeritaDetail!.createdAt,
          user: _currentBeritaDetail!.user,
          komentar: updatedKomentar, 
        );
        notifyListeners();
      }
    } else {
      throw Exception('Gagal menambahkan komentar: ${jsonDecode(response.body)}');
    }
  }
}