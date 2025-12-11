import 'package:jastipie/services/database_service.dart';

class BookingService {

  /// CREATE BOOKING
  Future<int> createBooking(Map<String, dynamic> data) async {
    final db = await DatabaseService.instance.database;
    return await db.insert('bookings', data);
  }

  /// BOOKING MILIK JASTIPER → untuk halaman IncomingBookingPage
  Future<List<Map<String, dynamic>>> getBookingsForJastiper(int jastiperId) async {
    final db = await DatabaseService.instance.database;
    return await db.query(
      'bookings',
      where: "jastiper_id = ?",
      whereArgs: [jastiperId],
      orderBy: 'created_at DESC',
    );
  }

  /// BOOKING MILIK PENITIP → untuk MyBookingPage
  Future<List<Map<String, dynamic>>> getBookingsForPenitip(int penitipId) async {
    final db = await DatabaseService.instance.database;
    return await db.query(
      'bookings',
      where: "penitip_id = ?",
      whereArgs: [penitipId],
      orderBy: 'created_at DESC',
    );
  }

  /// UPDATE STATUS BOOKING (ACCEPT / REJECT / CONFIRM)
  Future<int> updateStatus(int bookingId, String status) async {
    final db = await DatabaseService.instance.database;

    final result = await db.update(
      'bookings',
      {
        'status': status,
        'updated_at': DateTime.now().toString(),
      },
      where: 'id = ?',
      whereArgs: [bookingId],
    );

    /// Jika status = CONFIRMED → update TRIP quota + status REQUEST
    if (status == "CONFIRMED") {
      await db.rawUpdate("""
        UPDATE requests
        SET status = 'BOOKED'
        WHERE id = (SELECT request_id FROM bookings WHERE id = ?)
      """, [bookingId]);

      await db.rawUpdate("""
        UPDATE trips
        SET quota = quota - 1
        WHERE id = (SELECT trip_id FROM bookings WHERE id = ?)
      """, [bookingId]);
    }

    return result;
  }

// SELESAIKAN TRIP
  Future<void> completeTrip(int tripId) async {
  final db = await DatabaseService.instance.database;

      // 1. Set trip menjadi DONE
      await db.update(
        'trips',
        {
          'status': 'DONE',
          'updated_at': DateTime.now().toString(),
        },
        where: 'id = ?',
        whereArgs: [tripId],
      );

      // 2. Booking dengan status CONFIRMED → COMPLETED
      await db.rawUpdate("""
        UPDATE bookings
        SET status = 'COMPLETED', updated_at = ?
        WHERE trip_id = ? AND status = 'CONFIRMED'
      """, [DateTime.now().toString(), tripId]);

      // 3. Request untuk booking CONFIRMED → FINISHED
      await db.rawUpdate("""
        UPDATE requests
        SET status = 'FINISHED', updated_at = ?
        WHERE id IN (
          SELECT request_id FROM bookings 
          WHERE trip_id = ? AND status = 'COMPLETED'
        )
      """, [DateTime.now().toString(), tripId]);
    }
}
