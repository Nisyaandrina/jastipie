import 'package:jastipie/services/database_service.dart';

class RequestService {
  Future<List<Map<String, dynamic>>> getAllRequests() async {
    final db = await DatabaseService.instance.database;
    return await db.query('requests', orderBy: 'created_at DESC');
  }
  Future<int> createRequest(Map<String, dynamic> data) async {
    final db = await DatabaseService.instance.database;
    return await db.insert('requests', data);
  }
 Future<Map<String, dynamic>?> getRequestById(int id) async {
  final db = await DatabaseService.instance.database;
  final result = await db.query(
    'requests',
    where: 'id = ?',
    whereArgs: [id],
    limit: 1,
  );
  if (result.isNotEmpty) return result.first;
  return null;
}
}
