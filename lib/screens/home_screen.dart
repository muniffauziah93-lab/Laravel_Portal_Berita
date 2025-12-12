import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../data/auth_provider.dart';
import '../data/berita_provider.dart';
import '../models/berita.dart';
import 'berita_detail_screen.dart'; // Pastikan Anda membuat file ini

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Memulai pengambilan data berita saat screen pertama kali dibuat
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BeritaProvider>(context, listen: false).fetchBerita();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portal Berita Terkini'),
        backgroundColor: const Color(0xFF1E3A8A),
        actions: [
          // Menampilkan sapaan Halo, [Nama User]
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Text(
                'Halo, ${authProvider.user?.name.split(' ')[0] ?? 'User'}!',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ),
          // Tombol Logout
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              authProvider.logout();
            },
          ),
        ],
      ),
      body: Consumer<BeritaProvider>(
        builder: (context, beritaProvider, child) {
          // KONDISI 1: Loading data pertama kali
          if (beritaProvider.isLoadingList && beritaProvider.beritaList.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          
          // KONDISI 2: Tidak ada berita ditemukan
          if (beritaProvider.beritaList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Tidak ada berita saat ini.', style: TextStyle(fontSize: 16, color: Colors.grey)),
                  TextButton(
                    onPressed: beritaProvider.fetchBerita, // Tombol Muat Ulang
                    child: const Text('Muat Ulang'),
                  ),
                ],
              ),
            );
          }

          // KONDISI 3: Menampilkan daftar berita
          return RefreshIndicator(
            onRefresh: beritaProvider.fetchBerita, // Pull-to-refresh
            child: ListView.builder(
              itemCount: beritaProvider.beritaList.length,
              itemBuilder: (context, index) {
                // Menggunakan RepaintBoundary untuk mengoptimalkan kinerja rendering (mengatasi BLASTBufferQueue error)
                return RepaintBoundary(
                  child: _BeritaCard(berita: beritaProvider.beritaList[index]),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// --- WIDGET PEMBANTU: _BeritaCard ---

class _BeritaCard extends StatelessWidget {
  final Berita berita;
  const _BeritaCard({required this.berita});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          // Navigasi ke detail berita
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => BeritaDetailScreen(beritaId: berita.id)),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Berita (Optimasi Kinerja)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              child: CachedNetworkImage(
                // Menggunakan URL Berita atau Placeholder jika null/kosong
                imageUrl: (berita.imageUrl != null && berita.imageUrl!.isNotEmpty) 
                          ? berita.imageUrl! 
                          : 'https://via.placeholder.com/600x400.png?text=No+Image',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(height: 200, color: Colors.grey[200]),
                errorWidget: (context, url, error) => Container(height: 200, color: Colors.red[100], child: const Center(child: Icon(Icons.broken_image, size: 50, color: Colors.red))),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul Berita
                  Text(
                    berita.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A), 
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  
                  // Ringkasan Konten
                  Text(
                    berita.content,
                    style: TextStyle(color: Colors.grey[700]),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),

                  // Info Tambahan (Penulis dan Tanggal)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            berita.user?.name ?? 'Anonim',
                            style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                      Text(
                        DateFormat('dd MMM yyyy').format(berita.createdAt),
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}