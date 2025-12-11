import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

/// Session Manager untuk mengelola user session menggunakan SharedPreferences
/// 
/// Menyimpan data user setelah login dan mengambilnya saat dibutuhkan
/// tanpa perlu login ulang setiap kali app dibuka.
class SessionManager {
  static final SessionManager instance = SessionManager._init();
  
  SessionManager._init();

  // Keys untuk menyimpan data di SharedPreferences
  static const String _keyUserId = 'user_id';
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserRole = 'user_role';
  static const String _keyUserPhone = 'user_phone';
  static const String _keyUserRating = 'user_rating';
  static const String _keyIsLoggedIn = 'is_logged_in';

  /// Simpan session user setelah login berhasil
  /// 
  /// Dipanggil di login_page.dart setelah user berhasil login
  Future<void> saveSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setInt(_keyUserId, user.id ?? 0);
    await prefs.setString(_keyUserName, user.name);
    await prefs.setString(_keyUserEmail, user.email);
    await prefs.setString(_keyUserRole, user.role);
    await prefs.setString(_keyUserPhone, user.phone);
    await prefs.setBool(_keyIsLoggedIn, true);
    
    print('✅ Session saved for user: ${user.name} (ID: ${user.id})');
  }

  /// Dapatkan data user yang sedang login
  /// 
  /// Return UserModel jika user sudah login, null jika belum
  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    
    if (!isLoggedIn) {
      print('❌ No active session');
      return null;
    }

    final userId = prefs.getInt(_keyUserId);
    final userName = prefs.getString(_keyUserName);
    final userEmail = prefs.getString(_keyUserEmail);
    final userRole = prefs.getString(_keyUserRole);
    final userPhone = prefs.getString(_keyUserPhone);

    if (userId == null || userName == null || userEmail == null) {
      print('⚠️ Incomplete session data');
      return null;
    }

    print('✅ Current user: $userName (ID: $userId)');

    return UserModel(
      id: userId,
      name: userName,
      email: userEmail,
      password: '', // Jangan simpan password di session
      phone: userPhone ?? '',
      role: userRole ?? 'PENITIP',
    );
  }

  /// Dapatkan user ID yang sedang login
  /// 
  /// Return int (user ID) atau null jika belum login
  /// Berguna untuk operasi CRUD yang butuh user_id
  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    
    if (!isLoggedIn) {
      return null;
    }
    
    final userId = prefs.getInt(_keyUserId);
    print('🔑 User ID: $userId');
    return userId;
  }

  /// Dapatkan role user yang sedang login
  /// 
  /// Return 'JASTIPER' atau 'PENITIP' atau null
  Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    
    if (!isLoggedIn) {
      return null;
    }
    
    final role = prefs.getString(_keyUserRole);
    print('👤 User Role: $role');
    return role;
  }

  /// Dapatkan nama user yang sedang login
  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  /// Dapatkan email user yang sedang login
  Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail);
  }

  /// Cek apakah user sudah login atau belum
  /// 
  /// Return true jika sudah login, false jika belum
  /// Digunakan di splash_screen.dart untuk routing
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    print('🔐 Is Logged In: $loggedIn');
    return loggedIn;
  }

  /// Hapus session (logout)
  /// 
  /// Dipanggil saat user menekan tombol logout
  /// Menghapus semua data session dari SharedPreferences
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Hapus semua data session
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserName);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserRole);
    await prefs.remove(_keyUserPhone);
    await prefs.remove(_keyUserRating);
    await prefs.setBool(_keyIsLoggedIn, false);
    
    // Atau bisa gunakan clear() untuk hapus semua (hati-hati jika ada data lain)
    // await prefs.clear();
    
    print('🚪 Session cleared (logout)');
  }

  /// Update nama user di session
  /// Berguna jika user edit profil
  Future<void> updateUserName(String newName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, newName);
    print('✏️ User name updated: $newName');
  }

  /// Update phone user di session
  Future<void> updateUserPhone(String newPhone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserPhone, newPhone);
    print('✏️ User phone updated: $newPhone');
  }

  /// Debug: Print semua data session
  /// Untuk development/testing
  Future<void> printSessionData() async {
    final prefs = await SharedPreferences.getInstance();
    print('=== SESSION DATA ===');
    print('User ID: ${prefs.getInt(_keyUserId)}');
    print('Name: ${prefs.getString(_keyUserName)}');
    print('Email: ${prefs.getString(_keyUserEmail)}');
    print('Role: ${prefs.getString(_keyUserRole)}');
    print('Phone: ${prefs.getString(_keyUserPhone)}');
    print('Is Logged In: ${prefs.getBool(_keyIsLoggedIn)}');
    print('===================');
  }
}