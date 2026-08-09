import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' hide Transaction;
import '../models/transaction.dart';

/// Helper class untuk mengelola database SQLite.
/// Menggunakan Singleton Pattern agar hanya ada satu koneksi database.
class DatabaseHelper {
  // Singleton
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance =
      DatabaseHelper._privateConstructor();

  static Database? _database;

  static const String _databaseName = 'money_notes.db';
  static const int _databaseVersion = 1;
  static const String tableTransactions = 'transactions';

  /// Mendapatkan instance database.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Membuat atau membuka database.
  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  /// Membuat tabel saat database pertama kali dibuat.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableTransactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal TEXT NOT NULL,
        nominal REAL NOT NULL,
        keterangan TEXT,
        jenis TEXT NOT NULL
      )
    ''');
  }

  // =========================================================
  // CREATE
  // =========================================================

  /// Menambahkan transaksi baru.
  Future<int> insertTransaction(Transaction transaction) async {
    final db = await database;

    final row = transaction.toMap();
    row.remove('id'); // AUTOINCREMENT

    return await db.insert(tableTransactions, row);
  }

  // =========================================================
  // READ
  // =========================================================

  /// Mengambil seluruh transaksi.
  /// Bisa difilter berdasarkan rentang tanggal (startDate s.d. endDate)
  /// dan jenis transaksi ('Pemasukan' / 'Pengeluaran'). Jika jenis null
  /// atau bernilai 'Semua', filter jenis diabaikan.
  Future<List<Transaction>> getAllTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? jenis,
  }) async {
    final db = await database;

    final List<String> whereClauses = [];
    final List<dynamic> whereArgs = [];

    if (startDate != null) {
      final awal = DateTime(startDate.year, startDate.month, startDate.day);
      whereClauses.add('tanggal >= ?');
      whereArgs.add(awal.toIso8601String());
    }

    if (endDate != null) {
      final akhir = DateTime(
        endDate.year,
        endDate.month,
        endDate.day,
        23,
        59,
        59,
      );
      whereClauses.add('tanggal <= ?');
      whereArgs.add(akhir.toIso8601String());
    }

    if (jenis != null && jenis != 'Semua') {
      whereClauses.add('LOWER(jenis) = LOWER(?)');
      whereArgs.add(jenis);
    }

    final maps = await db.query(
      tableTransactions,
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'tanggal DESC',
    );

    return maps.map((map) => Transaction.fromMap(map)).toList();
  }

  /// Mengambil transaksi terbaru (default 5 data) untuk ditampilkan
  /// sebagai ringkasan di Home Page.
  Future<List<Transaction>> getRecentTransactions({int limit = 5}) async {
    final db = await database;

    final maps = await db.query(
      tableTransactions,
      orderBy: 'tanggal DESC',
      limit: limit,
    );

    return maps.map((map) => Transaction.fromMap(map)).toList();
  }

  // =========================================================
  // UPDATE
  // =========================================================

  /// Mengupdate data transaksi yang sudah ada di database.
  Future<int> updateTransaction(Transaction transaction) async {
    final db = await database;

    return await db.update(
      tableTransactions,
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  // =========================================================
  // DELETE
  // =========================================================

  /// Menghapus transaksi berdasarkan id.
  Future<int> deleteTransaction(int id) async {
    final db = await database;

    return await db.delete(
      tableTransactions,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
