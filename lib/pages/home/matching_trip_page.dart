import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../services/matching_service.dart';
import '../../services/booking_service.dart';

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

  @override
  void initState() {
    super.initState();
    loadMatchingTrips();
  }

  Future<void> loadMatchingTrips() async {
    final data = await matching.findMatchingTrips(widget.category);

    if (!mounted) return;

    setState(() {
      trips = data;
      loading = false;
    });
  }

  Future<void> bookTrip(Map<String, dynamic> trip) async {
    final newBooking = {
      'request_id': widget.requestId,
      'trip_id': trip['id'],
      'penitip_id': 1, // sementara, nanti pakai user login
      'jastiper_id': trip['jastiper_id'],
      'status': 'PENDING',
      'created_at': DateTime.now().toString(),
      'updated_at': DateTime.now().toString(),
    };

    await bookingService.createBooking(newBooking);

    messengerKey.currentState?.showSnackBar(
      const SnackBar(
        content: Text("Booking berhasil dibuat! Menunggu konfirmasi Jastiper."),
      ),
    );

    navKey.currentState?.pop(); // kembali setelah booking
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Trip Cocok (${widget.category})"),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : trips.isEmpty
              ? const Center(
                  child: Text(
                    "Tidak ada trip yang cocok untuk kategori ini.",
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: trips.map((trip) {
                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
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

                            const SizedBox(height: 5),

                            Text(
                              "Tanggal: ${trip['date']}",
                              style: const TextStyle(fontSize: 14),
                            ),

                            Text(
                              "Kuota tersisa: ${trip['quota']}",
                              style: const TextStyle(fontSize: 14),
                            ),

                            const SizedBox(height: 10),

                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                onPressed: () => bookTrip(trip),
                                child: const Text("BOOK TRIP"),
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
    );
  }
}
