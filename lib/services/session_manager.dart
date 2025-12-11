import '../models/user.dart';
import 'database_service.dart';

class SessionManager {
  static final SessionManager _instance = SessionManager._internal();
  static SessionManager get instance => _instance;
  
  SessionManager._internal();

  final _dbService = DatabaseService.instance;
  static const String _sessionTable = 'session';

  // ✅ Cek apakah tabel session ada
  Future<bool> _tableExists() async {
    try {
      final db = await _dbService.database;
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='$_sessionTable'"
      );
      return result.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Buat tabel session jika belum ada
  Future<void> _createSessionTableIfNotExists() async {
    try {
      final db = await _dbService.database;
      final exists = await _tableExists();
      
      if (!exists) {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS $_sessionTable(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            email TEXT NOT NULL,
            role TEXT NOT NULL,
            phone TEXT,
            created_at TEXT DEFAULT CURRENT_TIMESTAMP
          );
        ''');
      }
    } catch (e) {
      // Silent error
    }
  }

  // Simpan session setelah login
  Future<void> saveSession(UserModel user) async {
    try {
      await _createSessionTableIfNotExists();
      
      final db = await _dbService.database;
      
      // Hapus session lama dulu
      await db.delete(_sessionTable);
      
      // Insert session baru
      await db.insert(_sessionTable, {
        'user_id': user.id,
        'name': user.name,
        'email': user.email,
        'role': user.role,
        'phone': user.phone,
      });
    } catch (e) {
      rethrow;
    }
  }

  // Ambil user ID
  Future<int?> getUserId() async {
    try {
      await _createSessionTableIfNotExists();
      
      final db = await _dbService.database;
      final result = await db.query(_sessionTable, limit: 1);
      
      if (result.isEmpty) return null;
      return result.first['user_id'] as int?;
    } catch (e) {
      return null;
    }
  }

  // Ambil data user lengkap
  Future<UserModel?> getCurrentUser() async {
    try {
      await _createSessionTableIfNotExists();
      
      final db = await _dbService.database;
      final result = await db.query(_sessionTable, limit: 1);
      
      if (result.isEmpty) return null;
      
      final session = result.first;
      return UserModel(
        id: session['user_id'] as int?,
        name: session['name'] as String? ?? '',
        email: session['email'] as String? ?? '',
        password: '',
        role: session['role'] as String? ?? '',
        phone: session['phone'] as String? ?? '',
      );
    } catch (e) {
      return null;
    }
  }

  // Cek apakah user sudah login
  Future<bool> isLoggedIn() async {
    try {
      await _createSessionTableIfNotExists();
      
      final db = await _dbService.database;
      final result = await db.query(_sessionTable, limit: 1);
      return result.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Hapus session (logout)
  Future<void> clearSession() async {
    try {
      final exists = await _tableExists();
      if (!exists) return;
      
      final db = await _dbService.database;
      await db.delete(_sessionTable);
    } catch (e) {
      // Silent error
    }
  }

  // Ambil role user
  Future<String?> getUserRole() async {
    try {
      await _createSessionTableIfNotExists();
      
      final db = await _dbService.database;
      final result = await db.query(_sessionTable, limit: 1);
      
      if (result.isEmpty) return null;
      return result.first['role'] as String?;
    } catch (e) {
      return null;
    }
  }
}