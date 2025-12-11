import '../models/user.dart';
import 'database_service.dart';

class SessionManager {
  static final SessionManager _instance = SessionManager._internal();
  static SessionManager get instance => _instance;
  
  SessionManager._internal();

  final _dbService = DatabaseService.instance;
  static const String _sessionTable = 'session';

  // Simpan session setelah login
  Future<void> saveSession(UserModel user) async {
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
  }

  // Ambil user ID
  Future<int?> getUserId() async {
    final db = await _dbService.database;
    final result = await db.query(_sessionTable, limit: 1);
    
    if (result.isEmpty) return null;
    return result.first['user_id'] as int?;
  }

  // Ambil data user lengkap
  Future<UserModel?> getCurrentUser() async {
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
  }

  // Cek apakah user sudah login
  Future<bool> isLoggedIn() async {
    final db = await _dbService.database;
    final result = await db.query(_sessionTable, limit: 1);
    return result.isNotEmpty;
  }

  // Hapus session (logout)
  Future<void> clearSession() async {
    final db = await _dbService.database;
    await db.delete(_sessionTable);
  }

  // Ambil role user
  Future<String?> getUserRole() async {
    final db = await _dbService.database;
    final result = await db.query(_sessionTable, limit: 1);
    
    if (result.isEmpty) return null;
    return result.first['role'] as String?;
  }
}