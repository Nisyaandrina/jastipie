// File: lib/services/trip_service.dart
import 'database_service.dart'; // ✅ Tanpa package name

class TripService {
  Future<List<Map<String, dynamic>>> getAllTrips() async {
    final db = await DatabaseService.instance.database;
    return await db.query('trips', orderBy: 'created_at DESC');
  }

  Future<int> createTrip(Map<String, dynamic> data) async {
    final db = await DatabaseService.instance.database;
    return await db.insert('trips', data);
  }

  /// Ambil 1 trip berdasarkan ID
  Future<Map<String, dynamic>?> getTripById(int id) async {
    final db = await DatabaseService.instance.database;

    final result = await db.query(
      'trips',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  /// Update trip
  Future<int> updateTrip(int id, Map<String, dynamic> data) async {
    final db = await DatabaseService.instance.database;
    return await db.update(
      'trips',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Hapus trip
  Future<int> deleteTrip(int id) async {
    final db = await DatabaseService.instance.database;
    return await db.delete(
      'trips',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}