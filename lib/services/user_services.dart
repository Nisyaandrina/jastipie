import 'package:jastipie/services/database_service.dart';
import '../models/user.dart';

class UserService {
  Future<int> register(UserModel user) async {
    final db = await DatabaseService.instance.database;

    return await db.insert('users', user.toJson());
  }

  Future<UserModel?> login(String email, String password) async {
    final db = await DatabaseService.instance.database;

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (result.isNotEmpty) {
      return UserModel.fromJson(result.first);
    }
    return null;
  }
}
