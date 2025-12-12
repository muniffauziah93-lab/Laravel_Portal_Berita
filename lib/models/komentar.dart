import 'user.dart';

class Komentar {
  final int id;
  final int beritaId;
  final String content;
  final DateTime createdAt;
  final User user;

  Komentar({
    required this.id,
    required this.beritaId,
    required this.content,
    required this.createdAt,
    required this.user,
  });

  factory Komentar.fromJson(Map<String, dynamic> json) {
    return Komentar(
      id: json['id'],
      beritaId: json['news_id'], // Disesuaikan dengan DB Laravel
      content: json['content'],
      createdAt: DateTime.parse(json['created_at']),
      user: User.fromJson(json['user']),
    );
  }
}