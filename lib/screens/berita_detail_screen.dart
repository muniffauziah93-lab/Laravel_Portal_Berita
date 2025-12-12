import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../data/berita_provider.dart'; // Sesuaikan dengan struktur folder baru
import '../data/auth_provider.dart';  // Sesuaikan dengan struktur folder baru
import '../models/berita.dart';
import '../models/komentar.dart';

class BeritaDetailScreen extends StatefulWidget {
  // Menerima ID berita dari HomeScreen
  final int beritaId; 
  const BeritaDetailScreen({Key? key, required this.beritaId}) : super(key: key);

  @override
  State<BeritaDetailScreen> createState() => _BeritaDetailScreenState();
}

class _BeritaDetailScreenState extends State<BeritaDetailScreen> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Memuat detail berita segera setelah screen dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BeritaProvider>(context, listen: false).fetchBeritaDetail(widget.beritaId);
    });
  }

  void _submitComment(BeritaProvider newsProvider) async {
    // Validasi input komentar
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Komentar tidak boleh kosong'), backgroundColor: Colors.orange),
      );
      return;
    }

    try {
      // Memanggil API untuk menambahkan komentar
      await newsProvider.addKomentar(widget.beritaId, _commentController.text);
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Komentar berhasil ditambahkan'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
      _commentController.clear();
    } catch (e) {
       if(mounted) {
        // Menangani error koneksi atau error dari API Laravel
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menambahkan komentar: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Berita'),
        backgroundColor: const Color(0xFF1E3A8A),
      ),
      body: Consumer<BeritaProvider>(
        builder: (context, beritaProvider, child) {
          // KONDISI 1: Loading Detail
          if (beritaProvider.isLoadingDetail && beritaProvider.currentBeritaDetail == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final berita = beritaProvider.currentBeritaDetail;
          // KONDISI 2: Berita tidak ditemukan (atau error)
          if (berita == null) {
            return const Center(child: Text('Berita tidak ditemukan.'));
          }
          
          // KONDISI 3: Menampilkan Detail
          return _buildNewsDetail(context, berita, beritaProvider);
        },
      ),
    );
  }

  Widget _buildNewsDetail(BuildContext context, Berita berita, BeritaProvider beritaProvider) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gambar Header (Menggunakan CachedNetworkImage)
          if (berita.imageUrl != null && berita.imageUrl!.isNotEmpty)
            CachedNetworkImage(
              imageUrl: berita.imageUrl!,
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(height: 250, color: Colors.grey[200]),
              errorWidget: (context, url, error) => Container(height: 250, color: Colors.red[100], child: const Icon(Icons.broken_image, size: 60, color: Colors.red)),
            ),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Judul
                Text(
                  berita.title,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.black87),
                ),
                const SizedBox(height: 12),

                // Info Meta (Penulis & Tanggal)
                Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text('By ${berita.user?.name ?? 'Anonim'}', style: const TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                    const SizedBox(width: 15),
                    const Icon(Icons.access_time, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(DateFormat('dd MMMM yyyy').format(berita.createdAt), style: const TextStyle(color: Colors.grey)),
                  ],
                ),
                const Divider(height: 30),

                // Konten Berita
                Text(
                  berita.content,
                  style: const TextStyle(fontSize: 17, height: 1.6, color: Colors.black),
                  textAlign: TextAlign.justify,
                ),
                const Divider(height: 30),

                // Komentar Section
                _buildCommentSection(context, berita, beritaProvider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentSection(BuildContext context, Berita berita, BeritaProvider beritaProvider) {
    // Memeriksa status autentikasi dari AuthProvider
    final isAuthenticated = Provider.of<AuthProvider>(context, listen: false).isAuthenticated;
    final comments = berita.komentar ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Komentar
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E3A8A), Color(0xFF3B5E91)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Komentar (${comments.length})',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${comments.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Input Komentar (Hanya jika terautentikasi)
        if (isAuthenticated)
          Container(
            margin: const EdgeInsets.only(bottom: 25),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF1E3A8A).withOpacity(0.2), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tambah Komentar',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _commentController,
                  decoration: InputDecoration(
                    hintText: 'Bagikan pandangan Anda...',
                    hintStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.grey, width: 0.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF1E3A8A), width: 1.5),
                    ),
                  ),
                  maxLines: 3,
                  minLines: 2,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _submitComment(beritaProvider),
                    icon: const Icon(Icons.send, size: 18),
                    label: const Text('Kirim Komentar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            margin: const EdgeInsets.only(bottom: 25),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade50, Colors.amber.shade50],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade200, width: 1),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.orange.shade700, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Silahkan login untuk menambahkan komentar',
                    style: TextStyle(
                      color: Colors.orange.shade700,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Daftar Komentar
        if (comments.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Column(
                children: [
                  Icon(Icons.comment_outlined, size: 48, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada komentar',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                  ),
                  Text(
                    'Jadilah yang pertama memberikan komentar',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: comments.length,
            itemBuilder: (context, index) => _buildCommentTile(comments[index], index),
          ),
      ],
    );
  }

  // Widget untuk menampilkan satu item komentar
  Widget _buildCommentTile(Komentar comment, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header - Nama & Tanggal
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  // Avatar
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF1E3A8A).withOpacity(0.8),
                          Color(0xFF3B5E91).withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Center(
                      child: Text(
                        comment.user.name.isNotEmpty ? comment.user.name[0].toUpperCase() : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comment.user.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        DateFormat('dd MMM yyyy - HH:mm').format(comment.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '#${index + 1}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Divider
          Divider(color: Colors.grey.shade200, height: 1),
          const SizedBox(height: 10),
          // Konten Komentar
          Text(
            comment.content,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade800,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}