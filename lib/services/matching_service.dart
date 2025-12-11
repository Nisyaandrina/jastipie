import 'package:jastipie/services/database_service.dart';

class MatchingService {
  /// Mencari trip yang cocok untuk sebuah request
  Future<List<Map<String, dynamic>>> findMatchingTrips(String category) async {
    final db = await DatabaseService.instance.database;

    // Matching berdasarkan kategori barang
    return await db.query(
      'trips',
      where: "status = 'OPEN'",
    );
  }

  /// Mencari request yang cocok untuk sebuah trip
  Future<List<Map<String, dynamic>>> findMatchingRequests() async {
    final db = await DatabaseService.instance.database;

    return await db.query(
      'requests',
      where: "status = 'PENDING'",
    );
  }
}
