import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../services/booking_service.dart';

class IncomingBookingPage extends StatefulWidget {
  const IncomingBookingPage({super.key});

  @override
  State<IncomingBookingPage> createState() => _IncomingBookingPageState();
}

class _IncomingBookingPageState extends State<IncomingBookingPage> {
  final bookingService = BookingService();

  List<Map<String, dynamic>> bookings = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  Future<void> loadBookings() async {
    // sementara: jastiper id = 1
    final data = await bookingService.getBookingsForJastiper(1);

    // hanya tampilkan yang PENDING
    final pending = data.where((b) => b['status'] == "PENDING").toList();

    setState(() {
      bookings = pending;
      loading = false;
    });
  }

  Future<void> updateStatus(int id, String status) async {
    await bookingService.updateStatus(id, status);

    messengerKey.currentState?.showSnackBar(
      SnackBar(content: Text("Booking $status")),
    );

    loadBookings(); // refresh data
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Booking Masuk")),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : bookings.isEmpty
              ? const Center(child: Text("Tidak ada booking pending."))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: bookings.map((b) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Booking ID: ${b['id']}",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text("Request ID: ${b['request_id']}"),
                            Text("Trip ID: ${b['trip_id']}"),
                            Text("Status: ${b['status']}"),

                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      updateStatus(b['id'], "ACCEPTED");
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                    ),
                                    child: const Text("ACCEPT"),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      updateStatus(b['id'], "REJECTED");
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    child: const Text("REJECT"),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            // Tombol CONFIRM (yang barengin request + quota)
                            ElevatedButton(
                              onPressed: () {
                                updateStatus(b['id'], "CONFIRMED");
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                              ),
                              child: const Text("CONFIRM (Kurangi Kuota)"),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
    );
  }
}
