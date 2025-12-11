import 'package:flutter/material.dart';
import '../../main.dart';
import '../../services/matching_service.dart';
import '../../services/booking_service.dart';
import '../../services/session_manager.dart';

class MatchingTripPage extends StatefulWidget {
  final int requestId;
  final String category;

  const MatchingTripPage({
    super.key,
    required this.requestId,
    required this.category,
  });

  @override
  State<MatchingTripPage> createState() => _MatchingTripPageState();
}

class _MatchingTripPageState extends State<MatchingTripPage> {
  final matching = MatchingService();
  final bookingService = BookingService();

  List<Map<String, dynamic>> trips = [];
  bool loading = true;
  bool isBooking = false;
  int? bookingTripId;

  @override
  void initState() {
    super.initState();
    loadMatchingTrips();
  }

  Future<void> loadMatchingTrips() async {
    setState(() => loading = true);

    try {
      final data = await matching.findMatchingTrips(widget.category);

      if (!mounted) return;

      // Filter hanya trip yang OPEN dan quota > 0
      final availableTrips = data.where((trip) {
        return trip['status'] == 'OPEN' && 
               (trip['quota'] ?? 0) > 0;
      }).toList();

      setState(() {
        trips = availableTrips;
        loading = false;
      });
    } catch (e) {
      print('Error loading trips: $e');
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  /// Book trip dengan session management
  Future<void> bookTrip(Map<String, dynamic> trip) async {
    setState(() {
      isBooking = true;
      bookingTripId = trip['id'];
    });

    try {
      // ✅ Ambil user ID dari session (BUKAN hardcode!)
      final userId = await SessionManager.instance.getUserId();

      // Cek apakah user sudah login
      if (userId == null) {
        messengerKey.currentState?.showSnackBar(
          const SnackBar(
            content: Text("Sesi login berakhir. Silakan login kembali."),
            backgroundColor: Colors.red,
          ),
        );
        
        // Redirect ke login
        navKey.currentState?.pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
        return;
      }

      // Cek role user (harus PENITIP)
      final userRole = await SessionManager.instance.getUserRole();
      if (userRole != 'PENITIP') {
        messengerKey.currentState?.showSnackBar(
          const SnackBar(
            content: Text("Hanya Penitip yang dapat melakukan booking!"),
            backgroundColor: Colors.orange,
          ),
        );
        setState(() {
          isBooking = false;
          bookingTripId = null;
        });
        return;
      }

      // Data booking baru
      final newBooking = {
        'request_id': widget.requestId,
        'trip_id': trip['id'],
        'penitip_id': userId, // ✅ Dari session
        'jastiper_id': trip['jastiper_id'],
        'status': 'PENDING',
        'total_price': 0, // Akan diatur kemudian
        'created_at': DateTime.now().toString(),
        'updated_at': DateTime.now().toString(),
      };

      // Simpan booking
      await bookingService.createBooking(newBooking);

      // Tampilkan success message
      messengerKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text(
            "✅ Booking berhasil dibuat! Menunggu konfirmasi Jastiper.",
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );

      // Kembali ke halaman sebelumnya
      navKey.currentState?.pop();

    } catch (e) {
      messengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isBooking = false;
          bookingTripId = null;
        });
      }
    }
  }

  /// Konfirmasi sebelum booking
  Future<void> confirmBooking(Map<String, dynamic> trip) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Booking'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Anda akan booking trip:'),
            const SizedBox(height: 12),
            Text(
              trip['destination'],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text('Tanggal: ${trip['date']}'),
            Text('Kuota tersisa: ${trip['quota']}'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Booking akan menunggu konfirmasi dari Jastiper',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, Book Trip'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      bookTrip(trip);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Trip Cocok (${widget.category})"),
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : trips.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Tidak ada trip yang cocok",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Coba lagi nanti atau buat request dengan kategori lain",
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.refresh),
                          label: const Text("Refresh"),
                          onPressed: loadMatchingTrips,
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadMatchingTrips,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: trips.length,
                    itemBuilder: (context, index) {
                      final trip = trips[index];
                      final tripId = trip['id'];
                      final isCurrentlyBooking = isBooking && bookingTripId == tripId;

                      return Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header dengan icon
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.flight_takeoff,
                                      color: Color(0xFF2196F3),
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          trip['destination'],
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Trip #${trip['id']}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const Divider(height: 24),

                              // Info trip
                              _buildInfoRow(
                                Icons.calendar_today,
                                "Tanggal",
                                trip['date'],
                              ),
                              const SizedBox(height: 8),
                              _buildInfoRow(
                                Icons.shopping_bag_outlined,
                                "Kuota tersisa",
                                "${trip['quota']} barang",
                              ),
                              const SizedBox(height: 8),
                              _buildInfoRow(
                                Icons.check_circle_outline,
                                "Status",
                                trip['status'],
                                valueColor: Colors.green,
                              ),

                              const SizedBox(height: 16),

                              // Book Button
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton.icon(
                                  onPressed: isCurrentlyBooking
                                      ? null
                                      : () => confirmBooking(trip),
                                  icon: isCurrentlyBooking
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    Colors.white),
                                          ),
                                        )
                                      : const Icon(Icons.bookmark_add),
                                  label: Text(
                                    isCurrentlyBooking
                                        ? "Memproses..."
                                        : "BOOK TRIP",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value,
      {Color? valueColor}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          "$label: ",
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}