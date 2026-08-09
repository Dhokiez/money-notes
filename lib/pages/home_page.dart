// ignore_for_file: avoid_print
import 'login_page.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../database/database_helper.dart';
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

  List<Transaction> _recentTransactions = [];
  bool _isLoadingRecent = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _loadRecentTransactions();
  }

  /// Mengambil 5 transaksi terbaru dari database SQLite.
  Future<void> _loadRecentTransactions() async {
    setState(() {
      _isLoadingRecent = true;
    });
    final recent = await DatabaseHelper.instance.getRecentTransactions(limit: 5);
    if (!mounted) return;
    setState(() {
      _recentTransactions = recent;
      _isLoadingRecent = false;
    });
  }

  String _formatRupiah(double value) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(value);
  }

  String _formatTanggal(DateTime date) {
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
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
    _loadRecentTransactions();
  }

  Future<void> tambahTransaksi() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TransactionFormPage()),
    );
    _loadRecentTransactions();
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

                  // ---- Section: Transaksi Terbaru ----
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Transaksi Terbaru',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E),
                        ),
                      ),
                      TextButton(
                        onPressed: tampilkanDaftarTransaksi,
                        child: const Text('Lihat Semua'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (_isLoadingRecent)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_recentTransactions.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.receipt_long_rounded,
                              size: 56,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Belum ada transaksi',
                              style: TextStyle(color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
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
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        itemCount: _recentTransactions.length,
                        separatorBuilder: (context, index) => const Divider(
                          height: 1,
                          thickness: 1,
                          indent: 70,
                          color: Color(0xFFEEEEEE),
                        ),
                        itemBuilder: (context, index) {
                          final transaction = _recentTransactions[index];
                          final bool isPemasukan =
                              transaction.jenis.toLowerCase() == 'pemasukan';
                          final Color jenisColor = isPemasukan
                              ? const Color(0xFF2E7D32)
                              : const Color(0xFFC62828);
                          final IconData jenisIcon = isPemasukan
                              ? Icons.arrow_downward_rounded
                              : Icons.arrow_upward_rounded;

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            leading: CircleAvatar(
                              radius: 22,
                              backgroundColor: jenisColor.withValues(alpha: 0.1),
                              child: Icon(jenisIcon, color: jenisColor, size: 20),
                            ),
                            title: Text(
                              transaction.keterangan ?? '-',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              _formatTanggal(transaction.tanggal),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            trailing: Text(
                              '${isPemasukan ? '+' : '-'}${_formatRupiah(transaction.nominal)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: jenisColor,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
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
