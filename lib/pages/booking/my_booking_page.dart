import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../services/booking_service.dart';

class MyBookingPage extends StatefulWidget {
  const MyBookingPage({super.key});

  @override
  State<MyBookingPage> createState() => _MyBookingPageState();
}

class _MyBookingPageState extends State<MyBookingPage> {
  final bookingService = BookingService();

  List<Map<String, dynamic>> myBookings = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadMyBookings();
  }

  Future<void> loadMyBookings() async {
    final data = await bookingService.getBookingsForPenitip(1);

    setState(() {
      myBookings = data;
      loading = false;
    });
  }

  Future<void> cancelBooking(int bookingId) async {
    await bookingService.updateStatus(bookingId, "CANCELED");

    messengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text("Booking dibatalkan.")),
    );

    loadMyBookings();
  }

  Color statusColor(String s) {
    switch (s) {
      case "PENDING": return Colors.orange;
      case "ACCEPTED": return Colors.blue;
      case "REJECTED": return Colors.red;
      case "CONFIRMED": return Colors.green;
      case "COMPLETED": return Colors.purple;
      case "CANCELED": return Colors.grey;
      default: return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Booking Saya")),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : myBookings.isEmpty
              ? const Center(child: Text("Belum ada booking"))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: myBookings.map((b) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Booking #${b['id']}",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),

                            const SizedBox(height: 8),

                            Text("Request ID: ${b['request_id']}"),
                            Text("Trip ID: ${b['trip_id']}"),

                            const SizedBox(height: 10),

                            Row(
                              children: [
                                const Text("Status: "),
                                Text(
                                  b['status'],
                                  style: TextStyle(
                                      color: statusColor(b['status']),
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            if (b['status'] == "PENDING")
                              ElevatedButton(
                                onPressed: () => cancelBooking(b['id']),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                child: const Text("Batalkan"),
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
