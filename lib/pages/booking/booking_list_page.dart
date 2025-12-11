import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../services/booking_service.dart';
import '../../services/request_service.dart';
import '../../services/trip_service.dart';

class BookingListPage extends StatefulWidget {
  final int jastiperId;

  const BookingListPage({super.key, required this.jastiperId});

  @override
  State<BookingListPage> createState() => _BookingListPageState();
}

class _BookingListPageState extends State<BookingListPage> {
  final bookingService = BookingService();
  final requestService = RequestService();
  final tripService = TripService();

  List<Map<String, dynamic>> bookings = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  Future<void> loadBookings() async {
    final data =
        await bookingService.getBookingsForJastiper(widget.jastiperId);

    if (!mounted) return;

    setState(() {
      bookings = data;
      loading = false;
    });
  }

  Future<void> updateBooking(int bookingId, String newStatus) async {
    await bookingService.updateStatus(bookingId, newStatus);

    messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          newStatus == "CONFIRMED"
              ? "Booking telah dikonfirmasi!"
              : "Booking telah ditolak.",
        ),
      ),
    );

    loadBookings(); // refresh list
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Booking Masuk")),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : bookings.isEmpty
              ? const Center(
                  child: Text(
                    "Belum ada booking masuk.",
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: bookings.map((b) {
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
                              "Booking ID: ${b['id']}",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text("Request ID : ${b['request_id']}"),
                            Text("Trip ID    : ${b['trip_id']}"),
                            Text("Penitip ID : ${b['penitip_id']}"),
                            Text("Status     : ${b['status']}"),

                            const SizedBox(height: 12),

                            if (b['status'] == 'PENDING')
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      updateBooking(b['id'], "CANCELED");
                                    },
                                    child: const Text(
                                      "TOLAK",
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: () {
                                      updateBooking(b['id'], "CONFIRMED");
                                    },
                                    child: const Text("TERIMA"),
                                  ),
                                ],
                              )
                            else
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  "Status: ${b['status']}",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: b['status'] == "CONFIRMED"
                                        ? Colors.green
                                        : Colors.red,
                                  ),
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
