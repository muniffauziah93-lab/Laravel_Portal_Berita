# Panduan Fitur Komentar - Portal Berita App

## 📋 Daftar Isi
1. [Database Structure](#database-structure)
2. [Fitur Komentar](#fitur-komentar)
3. [UI Design](#ui-design)
4. [Cara Menggunakan](#cara-menggunakan)

## 🗄️ Database Structure

### 3 Tabel Utama:

#### 1. **users** (Pengguna)
```
├── id (Primary Key)
├── name (Nama pengguna)
├── email (Email unik)
├── email_verified_at (Verifikasi email)
├── password (Password terenkripsi)
├── remember_token
├── created_at
└── updated_at
```

#### 2. **news** (Berita)
```
├── id (Primary Key)
├── title (Judul berita)
├── content (Isi konten)
├── image_url (URL gambar)
├── user_id (Foreign Key - pembuat berita)
├── created_at
└── updated_at
```

#### 3. **comments** (Komentar)
```
├── id (Primary Key)
├── content (Isi komentar)
├── news_id (Foreign Key - berita yang dikomentar)
├── user_id (Foreign Key - pembuat komentar)
├── created_at
└── updated_at
```

### Relasi Database:
```
User (1) ---> (M) News
User (1) ---> (M) Comments
News (1) ---> (M) Comments
```

## ✨ Fitur Komentar

### ✅ Fitur yang Sudah Tersedia:

1. **Tambah Komentar**
   - User yang sudah login dapat menambahkan komentar pada setiap berita
   - Komentar ditampilkan langsung setelah diklik tombol "Kirim Komentar"
   - Validasi input: komentar tidak boleh kosong
   - Notifikasi sukses/error dengan SnackBar

2. **Tampil Daftar Komentar**
   - Semua komentar ditampilkan di bawah konten berita
   - Diurutkan dari yang terbaru ke terlama
   - Menampilkan nama pengguna, tanggal, dan isi komentar
   - Counter jumlah komentar di header

3. **Tampilan Responsif**
   - Avatar pengguna dengan initial nama
   - Waktu komentar yang jelas dan rapi
   - Design yang modern dan user-friendly

4. **Authentication Check**
   - Hanya user yang login bisa menambah komentar
   - User yang belum login akan melihat notifikasi untuk login

## 🎨 UI Design

### Tampilan Komentar (Beautiful Design):

```
┌─────────────────────────────────────┐
│  Komentar (5)            [5]        │ <- Header dengan counter
├─────────────────────────────────────┤
│  [Tambah Komentar]                  │
│  ┌─────────────────────────────────┐│
│  │ Bagikan pandangan Anda...      ││
│  └─────────────────────────────────┘│
│  [Kirim Komentar]                   │
└─────────────────────────────────────┘

[Setiap Komentar]
┌─────────────────────────────────────┐
│ [Avatar] Nama User         [#1]     │
│          12 Dec 2025 - 14:30        │
├─────────────────────────────────────┤
│ Isi komentar dari pengguna...       │
│ Bisa multiline, formatted dengan   │
│ style yang menarik                  │
└─────────────────────────────────────┘
```

### Color Scheme:
- **Primary**: `#1E3A8A` (Dark Blue)
- **Success**: `#10B981` (Green)
- **Error**: `#EF4444` (Red)
- **Background**: White dengan subtle shadow

### Features UI:
- ✅ Gradient header untuk section komentar
- ✅ Avatar dengan inisial nama
- ✅ Timestamp yang jelas (format: "12 Dec 2025 - 14:30")
- ✅ Counter nomor komentar (#1, #2, #3, dst)
- ✅ Border dan shadow untuk depth
- ✅ Divider antara info & konten komentar
- ✅ Empty state yang informatif

## 🚀 Cara Menggunakan

### 1. **Untuk User (Frontend)**

#### Login/Register
```
1. Buka aplikasi
2. Jika belum punya akun, pilih "Belum punya akun? Daftar di sini"
3. Isi nama, email, password
4. Klik "DAFTAR"
5. Akan kembali ke login screen
6. Login dengan email & password
```

#### Menambah Komentar
```
1. Login ke aplikasi
2. Buka Home Screen (daftar berita)
3. Pilih berita yang ingin dikomentar
4. Scroll ke bagian "Komentar"
5. Di field "Bagikan pandangan Anda..." tulis komentar
6. Klik "Kirim Komentar"
7. Komentar langsung muncul di daftar
```

#### Melihat Komentar
```
1. Buka detail berita
2. Scroll ke bagian "Komentar"
3. Lihat semua komentar yang telah ditambahkan
4. Komentar menampilkan:
   - Nama pembuat komentar
   - Waktu pembuatan
   - Nomor urut komentar
   - Isi komentar
```

### 2. **Setup Backend (Laravel)**

Lihat file [LARAVEL_DATABASE_SETUP.md](LARAVEL_DATABASE_SETUP.md) untuk:
- Membuat migrations
- Membuat models
- Membuat controllers
- Setup routes

Ringkasan cepat:
```bash
# 1. Jalankan migrations
php artisan migrate

# 2. (Optional) Seed sample data
php artisan db:seed --class=NewsSeeder

# 3. Start server
php artisan serve
```

## 📱 Struktur Flutter

### Models (`lib/models/`)
- `user.dart` - Model user
- `berita.dart` - Model berita (dengan relasi user & comments)
- `komentar.dart` - Model komentar (dengan relasi user)

### Screens (`lib/screens/`)
- `berita_detail_screen.dart` - Tempat komentar ditampilkan & ditambahkan
- Fitur komentar terintegrasi di sini

### Providers (`lib/data/`)
- `berita_provider.dart` - Manage state untuk berita & komentar
  - `fetchBeritaDetail()` - Load detail berita + comments
  - `addKomentar()` - Add new comment

### API Integration (`lib/data/`)
- `api_service.dart` - HTTP client
- `auth_service.dart` - Auth logic
- Endpoint: `POST /api/news/{newsId}/comments`

## 🔄 API Endpoints

### Create Comment
```
POST /api/news/{newsId}/comments
Headers: Authorization: Bearer {token}
Body: {
  "content": "Isi komentar"
}

Response 201:
{
  "message": "Comment added successfully",
  "comment": {
    "id": 1,
    "content": "Isi komentar",
    "news_id": 5,
    "user_id": 1,
    "created_at": "2025-12-12T14:30:00Z",
    "user": {
      "id": 1,
      "name": "John Doe",
      "email": "john@example.com"
    }
  }
}
```

### Get News Detail (dengan comments)
```
GET /api/news/{newsId}
Response 200:
{
  "id": 5,
  "title": "Breaking News",
  "content": "...",
  "image_url": "...",
  "user_id": 1,
  "created_at": "2025-12-10T10:00:00Z",
  "user": { ... },
  "comments": [
    {
      "id": 1,
      "content": "Great article!",
      "news_id": 5,
      "user_id": 2,
      "created_at": "2025-12-12T14:30:00Z",
      "user": { ... }
    }
  ]
}
```

## 🎯 Testing Checklist

- [ ] User dapat login/register
- [ ] User yang login bisa lihat tombol "Tambah Komentar"
- [ ] User yang belum login melihat pesan "Silahkan login"
- [ ] Komentar dapat ditambahkan dan langsung muncul
- [ ] Notifikasi sukses muncul saat komentar berhasil
- [ ] Error handling jika komentar kosong
- [ ] Waktu ditampilkan dengan format yang jelas
- [ ] Avatar dengan inisial nama ditampilkan
- [ ] Counter komentar update dengan benar
- [ ] UI responsive pada berbagai ukuran layar

## 📝 Catatan Penting

1. **Token Authentication**: Pastikan token Bearer di-include di setiap request yang memerlukan auth
2. **Validasi Input**: Komentar tidak boleh kosong
3. **Real-time Update**: Komentar baru langsung muncul tanpa perlu refresh
4. **Error Handling**: Ada handling untuk network error, server error, dan validation error

## 🔧 Troubleshooting

**Q: Komentar tidak muncul setelah diklik kirim?**
- A: Pastikan user sudah login
- Cek console log untuk error messages
- Verifikasi API endpoint di backend

**Q: "Token tidak ditemukan di server"?**
- A: Lihat file auth_service.dart
- Pastikan API Laravel mengembalikan `access_token`

**Q: Komentar kosong tidak bisa dikirim?**
- A: Normal! Ada validasi untuk mencegah komentar kosong
- Tulis komentar di field, lalu kirim

---

Selamat menggunakan fitur komentar! 🎉
