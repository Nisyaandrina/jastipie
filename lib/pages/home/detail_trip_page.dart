import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../services/trip_service.dart';
import '../../services/request_service.dart';
import '../../services/booking_service.dart';
import '../home/matching_request_page.dart';
import '../booking/booking_list_page.dart';

// Tambahkan widget Stateful
class DetailTripPage extends StatefulWidget {
  final int tripId;

  const DetailTripPage({super.key, required this.tripId});

  @override
  State<DetailTripPage> createState() => _DetailTripPageState();
}

class _DetailTripPageState extends State<DetailTripPage> {
  final tripService = TripService();
  final requestService = RequestService();
  final bookingService = BookingService();

  Map<String, dynamic>? trip;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadTripDetail();
  }

  Future<void> loadTripDetail() async {
    final data = await tripService.getTripById(widget.tripId);

    if (!mounted) return;

    setState(() {
      trip = data;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Trip"),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : trip == null
              ? const Center(child: Text("Trip tidak ditemukan"))
              : Padding(
                  padding: const EdgeInsets.all(20),
                  child: ListView(
                    children: [
                      /// TITLE
                      Text(
                        trip!['destination'] ?? '',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      /// TRIP INFO
                      Text(
                        "Tanggal  : ${trip!['date']}",
                        style: const TextStyle(fontSize: 16),
                      ),
                      Text(
                        "Kuota    : ${trip!['quota']}",
                        style: const TextStyle(fontSize: 16),
                      ),
                      Text(
                        "Status   : ${trip!['status']}",
                        style: TextStyle(
                          fontSize: 16,
                          color: trip!['status'] == "OPEN"
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 25),
                      /// BUTTON → LIHAT REQUEST YANG COCOK
                      ElevatedButton.icon(
                        onPressed: () {
                          navKey.currentState?.push(
                            MaterialPageRoute(
                              builder: (_) => const MatchingRequestPage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.search),
                        label: const Text("Lihat Request Cocok"),
                      ),
                      const SizedBox(height: 15),
                      /// BUTTON → LIHAT BOOKING MASUK
                      ElevatedButton.icon(
                        onPressed: () {
                          navKey.currentState?.push(
                            MaterialPageRoute(
                              builder: (_) => BookingListPage(
                                jastiperId: trip!['jastiper_id'],
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.list),
                        label: const Text("Booking Masuk"),
                      ),
                      //BUTTON SELESAIKAN TRIP
                      ElevatedButton(
                        onPressed: () async {
                          await bookingService.completeTrip(widget.tripId);
                          messengerKey.currentState?.showSnackBar(
                            const SnackBar(
                                content: Text("Trip berhasil diselesaikan!")),
                          );
                          navKey.currentState?.pop();
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green),
                        child: const Text("SELESAIKAN TRIP"),
                      ),
                    ],
                  ),
                ),
    );
  }
}
