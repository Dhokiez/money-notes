// ignore_for_file: avoid_print
import 'login_page.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import 'package:flutter/material.dart';
import '../models/transaction.dart';
import 'transaction_list_page.dart';
import 'transaction_form_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final String title = 'Money Notes'; // Tipe data String
  // Data Profil Mahasiswa menggunakan format Map
  Map<String, String> profileMhs = const {
    'nama': 'Dhokiez',
    'nim': '202311420024',
    'kelas': 'Praktikum Mobile Device Programming',
  };

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final UserModel? user = await AuthService().getUser();
    if (user != null) {
      setState(() {
        profileMhs = {
          'nama': user.name,
          'nim': user.username,
          'email': user.email,
          'kelas': 'Praktikum Mobile Device Programming',
        };
      });
    }
  }

  // FUNCTION: Untuk menampilkan list data transaksi ke console
  Future<void> tampilkanDaftarTransaksi() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TransactionListPage()),
    );
    setState(() {});
  }

  Future<void> tambahTransaksi() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TransactionFormPage()),
    );
    // Navigasi ke halaman daftar transaksi
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const TransactionListPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil list dummy data transaksi yang persisten dari class DummyData
    final List<Transaction> daftarTransaksi = DummyData.list;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Keluar',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Keluar'),
                  content: const Text(
                    'Apakah Anda yakin ingin keluar dari aplikasi?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),

                      child: const Text('Batal'),
                    ),

                    TextButton(
                      onPressed: () => Navigator.pop(context, true),

                      child: const Text(
                        'Keluar',

                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await AuthService().logout();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,

                    MaterialPageRoute(builder: (context) => const LoginPage()),
                    (route) => false,
                  );
                }
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ======== HEADER BIRU DENGAN PROFIL ========
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF1565C0),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),

              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
                child: Column(
                  children: [
                    // Avatar & Nama Profil (icon kiri, teks kanan)
                    Row(
                      children: [
                        Container(
                          width: 65,
                          height: 65,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,

                            border: Border.all(color: Colors.white, width: 2.5),
                            color: Colors.white.withValues(alpha: 0.2),
                          ),

                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),

                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                profileMhs['nama'] ?? '-',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 4),
                              Text(
                                'NIM: ${profileMhs['nim']}',

                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),

                                  fontSize: 14,
                                ),
                              ),

                              const SizedBox(height: 2),
                              Text(
                                profileMhs['kelas'] ?? '-',

                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),

                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // ======== KONTEN UTAMA ========
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---- Section: Akses Cepat ----
                  const Text(
                    'Akses Cepat',
                    style: TextStyle(
                      fontSize: 20,

                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A237E),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Tombol Lihat Transaksi
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),

                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),

                    child: Material(
                      color: Colors.transparent,

                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),

                        onTap: () {
                          tampilkanDaftarTransaksi();
                        },

                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),

                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF1565C0,
                                  ).withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),

                                child: const Icon(
                                  Icons.receipt_long_outlined,
                                  color: Color(0xFF1565C0),
                                  size: 24,
                                ),
                              ),

                              const SizedBox(width: 14),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Text(
                                      'Lihat Transaksi',
                                      style: TextStyle(
                                        fontSize: 15,

                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF263238),
                                      ),
                                    ),

                                    SizedBox(height: 2),

                                    Text(
                                      'History Transaksi',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                color: Colors.grey[400],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ],
        ),
      ),
      // FloatingActionButton untuk Tambah Transaksi
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          tambahTransaksi();
        },
        backgroundColor: const Color(0xFF1565C0),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}
