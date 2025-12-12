import 'user.dart';
import 'komentar.dart';

class Berita {
  final int id;
  final String title;
  final String content;
  final String? imageUrl;
  final DateTime createdAt;
  final User? user;
  final List<Komentar>? komentar;

  Berita({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    required this.createdAt,
    this.user,
    this.komentar,
  });

  factory Berita.fromJson(Map<String, dynamic> json) {
    List<Komentar>? parsedKomentar;
    if (json['comments'] != null) { 
      parsedKomentar = (json['comments'] as List)
          .map((c) => Komentar.fromJson(c))
          .toList();
    }

    return Berita(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      imageUrl: json['image_url'],
      createdAt: DateTime.parse(json['created_at']),
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      komentar: parsedKomentar,
    );
  }
}