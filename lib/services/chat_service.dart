import 'package:jastipie/services/database_service.dart';

class ChatService {
  // Send private message
  Future<int> sendPrivateMessage({
    required int senderId,
    required int receiverId,
    required String message,
  }) async {
    final db = await DatabaseService.instance.database;
    return await db.insert('chat', {
      'sender_id': senderId,
      'receiver_id': receiverId,
      'message': message,
      'timestamp': DateTime.now().toString(),
      'is_read': 0,
    });
  }

  // Get chat history
  Future<List<Map<String, dynamic>>> getChatHistory(
    int userId,
    int otherId,
  ) async {
    final db = await DatabaseService.instance.database;
    return await db.rawQuery('''
      SELECT * FROM chat
      WHERE (sender_id = ? AND receiver_id = ?)
         OR (sender_id = ? AND receiver_id = ?)
      ORDER BY timestamp ASC
    ''', [userId, otherId, otherId, userId]);
  }

  // Send group message
  Future<int> sendGroupMessage({
    required int tripId,
    required int senderId,
    required String message,
  }) async {
    final db = await DatabaseService.instance.database;
    return await db.insert('group_chat', {
      'trip_id': tripId,
      'sender_id': senderId,
      'message': message,
      'timestamp': DateTime.now().toString(),
    });
  }

  // Get group messages
  Future<List<Map<String, dynamic>>> getGroupMessages(int tripId) async {
    final db = await DatabaseService.instance.database;
    return await db.query(
      'group_chat',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'timestamp ASC',
    );
  }
}