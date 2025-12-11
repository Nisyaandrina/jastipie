import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('jastipie.db');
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

  Future _createDB(Database db, int version) async {
    // ✅ Tabel Session - PRIORITAS PERTAMA
    await db.execute('''
      CREATE TABLE IF NOT EXISTS session(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        role TEXT NOT NULL,
        phone TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      );
    ''');

    // Tabel User
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        phone TEXT NOT NULL,
        role TEXT NOT NULL,
        rating REAL DEFAULT 0.0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      );
    ''');

    // Tabel Trips
    await db.execute('''
      CREATE TABLE IF NOT EXISTS trips(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        jastiper_id INTEGER NOT NULL,
        destination TEXT NOT NULL,
        date TEXT NOT NULL,
        quota INTEGER DEFAULT 0,
        status TEXT DEFAULT 'OPEN',
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (jastiper_id) REFERENCES users(id)
      );
    ''');

    // Tabel Request
    await db.execute('''
      CREATE TABLE IF NOT EXISTS requests(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        penitip_id INTEGER NOT NULL,
        item_name TEXT NOT NULL,
        category TEXT NOT NULL,
        price_est REAL NOT NULL,
        weight REAL NOT NULL,
        note TEXT,
        status TEXT DEFAULT 'PENDING',
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (penitip_id) REFERENCES users(id)
      );
    ''');

    // Tabel Booking
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        request_id INTEGER NOT NULL,
        trip_id INTEGER NOT NULL,
        penitip_id INTEGER NOT NULL,
        jastiper_id INTEGER NOT NULL,
        status TEXT DEFAULT 'PENDING',
        total_price REAL DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (request_id) REFERENCES requests(id),
        FOREIGN KEY (trip_id) REFERENCES trips(id),
        FOREIGN KEY (penitip_id) REFERENCES users(id),
        FOREIGN KEY (jastiper_id) REFERENCES users(id)
      );
    ''');

    // Tabel Reviews
    await db.execute('''
      CREATE TABLE IF NOT EXISTS reviews(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_id INTEGER NOT NULL,
        reviewer_id INTEGER NOT NULL,
        reviewed_id INTEGER NOT NULL,
        rating REAL NOT NULL CHECK(rating >= 0 AND rating <= 5),
        comment TEXT,
        role TEXT NOT NULL,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (booking_id) REFERENCES bookings(id),
        FOREIGN KEY (reviewer_id) REFERENCES users(id),
        FOREIGN KEY (reviewed_id) REFERENCES users(id)
      );
    ''');

    // Tabel Chat
    await db.execute('''
      CREATE TABLE IF NOT EXISTS chat(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sender_id INTEGER NOT NULL,
        receiver_id INTEGER NOT NULL,
        message TEXT NOT NULL,
        timestamp TEXT DEFAULT CURRENT_TIMESTAMP,
        is_read INTEGER DEFAULT 0,
        FOREIGN KEY (sender_id) REFERENCES users(id),
        FOREIGN KEY (receiver_id) REFERENCES users(id)
      );
    ''');

    // Tabel Group Chat
    await db.execute('''
      CREATE TABLE IF NOT EXISTS group_chat(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        trip_id INTEGER NOT NULL,
        sender_id INTEGER NOT NULL,
        message TEXT NOT NULL,
        timestamp TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (trip_id) REFERENCES trips(id),
        FOREIGN KEY (sender_id) REFERENCES users(id)
      );
    ''');

    // Tabel Notification
    await db.execute('''
      CREATE TABLE IF NOT EXISTS notification(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        message TEXT NOT NULL,
        timestamp TEXT DEFAULT CURRENT_TIMESTAMP,
        is_read INTEGER DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users(id)
      );
    ''');

    // Insert dummy data untuk testing
    await _insertDummyData(db);
  }

  Future _insertDummyData(Database db) async {
    try {
      // Cek apakah sudah ada data
      final userCount = await db.query('users');
      if (userCount.isNotEmpty) {
        return;
      }

      // Dummy Users
      await db.insert('users', {
        'name': 'Jastiper Demo',
        'email': 'jastiper@demo.com',
        'password': '123456',
        'phone': '081234567890',
        'role': 'jastiper',
        'rating': 4.5,
      });

      await db.insert('users', {
        'name': 'Penitip Demo',
        'email': 'penitip@demo.com',
        'password': '123456',
        'phone': '081234567891',
        'role': 'penitip',
        'rating': 4.2,
      });

      // Dummy Trips
      await db.insert('trips', {
        'jastiper_id': 1,
        'destination': 'Bandung',
        'date': '2025-01-15',
        'quota': 5,
        'status': 'OPEN',
      });

      await db.insert('trips', {
        'jastiper_id': 1,
        'destination': 'Jakarta',
        'date': '2025-01-20',
        'quota': 3,
        'status': 'OPEN',
      });

      // Dummy Requests
      await db.insert('requests', {
        'penitip_id': 2,
        'item_name': 'Baju Khas Bandung',
        'category': 'Fashion',
        'price_est': 150000,
        'weight': 0.5,
        'note': 'Ukuran L, warna hitam',
        'status': 'PENDING',
      });

      await db.insert('requests', {
        'penitip_id': 2,
        'item_name': 'Makanan Khas Jakarta',
        'category': 'Food',
        'price_est': 100000,
        'weight': 1.0,
        'note': 'Kerak telor dan dodol',
        'status': 'PENDING',
      });
    } catch (e) {
      // Silent error
    }
  }

  Future<void> clearDatabase() async {
    try {
      final db = await database;
      
      // Clear semua tabel dengan urutan yang benar (child dulu, parent kemudian)
      await db.delete('session');
      await db.delete('bookings');
      await db.delete('requests');
      await db.delete('trips');
      await db.delete('reviews');
      await db.delete('chat');
      await db.delete('group_chat');
      await db.delete('notification');
      await db.delete('users');
    } catch (e) {
      // Silent error
    }
  }

  // Method untuk reset database (hapus file database)
  Future<void> resetDatabase() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'jastipie.db');
      
      if (_database != null) {
        await _database!.close();
        _database = null;
      }
      
      await deleteDatabase(path);
      
      // Reinitialize
      _database = await _initDB('jastipie.db');
    } catch (e) {
      // Silent error
    }
  }
}