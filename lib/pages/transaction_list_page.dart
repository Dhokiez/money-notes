import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../database/database_helper.dart';
import 'transaction_form_page.dart';

class TransactionListPage extends StatefulWidget {
  const TransactionListPage({super.key});

  @override
  State<TransactionListPage> createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage> {
  List<Transaction> _transactions = [];
  bool _isLoading = true;

  // ======== State Filter ========
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;
  String _filterJenis = 'Semua'; // 'Semua', 'Pemasukan', 'Pengeluaran'

  bool get _isFilterActive =>
      _filterStartDate != null ||
      _filterEndDate != null ||
      _filterJenis != 'Semua';

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  /// Memuat data transaksi dari SQLite sesuai filter yang aktif
  /// (rentang tanggal & kategori transaksi).
  Future<void> loadTransactions() async {
    setState(() {
      _isLoading = true;
    });

    final transactions = await DatabaseHelper.instance.getAllTransactions(
      startDate: _filterStartDate,
      endDate: _filterEndDate,
      jenis: _filterJenis,
    );

    setState(() {
      _transactions = transactions;
      _isLoading = false;
    });
  }

  /// Menampilkan Modal Bottom Sheet untuk mengatur filter rentang tanggal
  /// dan kategori transaksi.
  Future<void> _showFilterSheet() async {
    DateTime? tempStart = _filterStartDate;
    DateTime? tempEnd = _filterEndDate;
    String tempJenis = _filterJenis;

    final DateFormat displayFormat = DateFormat('dd MMM yyyy', 'id_ID');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> pickDate({required bool isStart}) async {
              final DateTime now = DateTime.now();
              final DateTime initial =
                  (isStart ? tempStart : tempEnd) ?? now;
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: initial,
                firstDate: DateTime(2000),
                lastDate: DateTime(now.year + 5),
              );
              if (picked != null) {
                setModalState(() {
                  if (isStart) {
                    tempStart = picked;
                  } else {
                    tempEnd = picked;
                  }
                });
              }
            }

            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Filter Transaksi',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF263238),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ---- Kategori Transaksi ----
                  const Text(
                    'Kategori',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: ['Semua', 'Pemasukan', 'Pengeluaran'].map((jenis) {
                      final bool selected = tempJenis == jenis;
                      return ChoiceChip(
                        label: Text(jenis),
                        selected: selected,
                        selectedColor: const Color(0xFF1565C0),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : const Color(0xFF263238),
                          fontWeight: FontWeight.w600,
                        ),
                        backgroundColor: const Color(0xFFF5F7FA),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: selected
                                ? const Color(0xFF1565C0)
                                : Colors.grey.shade300,
                          ),
                        ),
                        onSelected: (_) {
                          setModalState(() {
                            tempJenis = jenis;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // ---- Rentang Tanggal ----
                  const Text(
                    'Rentang Tanggal',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => pickDate(isStart: true),
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text(
                            tempStart == null
                                ? 'Tanggal Awal'
                                : displayFormat.format(tempStart!),
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(color: Colors.grey.shade400),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => pickDate(isStart: false),
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text(
                            tempEnd == null
                                ? 'Tanggal Akhir'
                                : displayFormat.format(tempEnd!),
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(color: Colors.grey.shade400),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ---- Tombol Aksi ----
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setModalState(() {
                              tempStart = null;
                              tempEnd = null;
                              tempJenis = 'Semua';
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _filterStartDate = tempStart;
                              _filterEndDate = tempEnd;
                              _filterJenis = tempJenis;
                            });
                            Navigator.pop(context);
                            loadTransactions();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1565C0),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Terapkan Filter',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Navigasi ke halaman Edit Transaksi.
  Future<void> handleEdit(Transaction transaction) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TransactionFormPage(transaction: transaction),
      ),
    );
    loadTransactions();
  }

  /// Menghapus transaksi dengan konfirmasi dialog.
  Future<void> handleDelete(Transaction transaction) async {
    bool? confirmDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 8),
            Text('Konfirmasi Hapus'),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus transaksi "${transaction.keterangan}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmDelete == true) {
      await DatabaseHelper.instance.deleteTransaction(transaction.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Transaksi berhasil dihapus!'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      loadTransactions();
    }
  }

  /// Format angka menjadi format Rupiah.
  String _formatRupiah(double value) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(value);
  }

  /// Format tanggal menjadi format Indonesia.
  String _formatTanggal(DateTime date) {
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daftar Transaksi',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1565C0),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.filter_list_rounded),
                tooltip: 'Filter Transaksi',
                onPressed: _showFilterSheet,
              ),
              if (_isFilterActive)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.orangeAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _transactions.isEmpty
          // Tampilan ketika belum ada transaksi
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_rounded,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isFilterActive
                        ? 'Tidak ada transaksi sesuai filter'
                        : 'Belum ada transaksi',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (_isFilterActive) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _filterStartDate = null;
                          _filterEndDate = null;
                          _filterJenis = 'Semua';
                        });
                        loadTransactions();
                      },
                      child: const Text('Reset Filter'),
                    ),
                  ],
                ],
              ),
            )
          // Daftar transaksi menggunakan ListView.builder
          : RefreshIndicator(
              onRefresh: loadTransactions,
              child: ListView.separated(
                padding: const EdgeInsets.only(top: 8, bottom: 80),
                itemCount: _transactions.length,
                separatorBuilder: (context, index) => const Divider(
                  height: 1.0,
                  thickness: 1.0,
                  indent: 70,
                  color: Color(0xFFEEEEEE),
                ),
                itemBuilder: (context, index) {
                  Transaction transaction = _transactions[index];
                  bool isPemasukan =
                      transaction.jenis.toLowerCase() == 'pemasukan';
                  Color jenisColor = isPemasukan
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFFC62828);
                  IconData jenisIcon = isPemasukan
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: jenisColor.withValues(alpha: 0.1),
                      child: Icon(jenisIcon, color: jenisColor, size: 24),
                    ),
                    title: Text(
                      transaction.keterangan ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 12,
                            color: Colors.grey[500],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatTanggal(transaction.tanggal),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${isPemasukan ? '+' : '-'}${_formatRupiah(transaction.nominal)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: jenisColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          height: 24,
                          width: 24,
                          child: PopupMenuButton<String>(
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.more_vert,
                              size: 18,
                              color: Colors.grey,
                            ),
                            onSelected: (value) {
                              if (value == 'edit') {
                                handleEdit(transaction);
                              }
                              if (value == 'delete') {
                                handleDelete(transaction);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, size: 18),
                                    SizedBox(width: 8),
                                    Text('Edit'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                      size: 18,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Hapus',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const TransactionFormPage(),
            ),
          );
          loadTransactions();
        },
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
