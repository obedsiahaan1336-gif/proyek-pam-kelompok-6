import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tickets_rs.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE offline_tickets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_id INTEGER UNIQUE,
        booking_code TEXT,
        queue_number INTEGER,
        patient_name TEXT,
        doctor_name TEXT,
        specialization_name TEXT,
        appointment_date TEXT,
        time_range TEXT,
        status TEXT,
        hospital_name TEXT,
        hospital_address TEXT,
        updated_at TEXT
      )
    ''');
  }

  Future<void> saveTicket(Map<String, dynamic> ticketData) async {
    final db = await instance.database;
    await db.insert(
      'offline_tickets',
      ticketData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getOfflineTickets() async {
    final db = await instance.database;
    return await db.query('offline_tickets', orderBy: 'id DESC');
  }

  Future<Map<String, dynamic>?> getTicketByBookingId(int bookingId) async {
    final db = await instance.database;
    final results = await db.query(
      'offline_tickets',
      where: 'booking_id = ?',
      whereArgs: [bookingId],
    );
    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }
}
