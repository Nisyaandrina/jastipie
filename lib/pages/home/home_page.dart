import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../services/trip_service.dart';
import '../../services/request_service.dart';
import '../home/matching_trip_page.dart';
import '../home/matching_request_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final tripService = TripService();
  final requestService = RequestService();

  List<Map<String, dynamic>> trips = [];
  List<Map<String, dynamic>> requests = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final tripData = await tripService.getAllTrips();
    final requestData = await requestService.getAllRequests();

    if (!mounted) return;

    setState(() {
      trips = tripData;
      requests = requestData;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("JASTIPIE"),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              navKey.currentState?.pushNamed('/addTrip');
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_bag),
            onPressed: () {
              navKey.currentState?.pushNamed('/addRequest');
            },
          ),
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    "Trip Aktif",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (trips.isEmpty)
                    const Text(
                      "Belum ada trip tersedia.",
                      style: TextStyle(color: Colors.grey),
                    ),

                  ...trips.map((trip) {
                    return Card(
                      child: ListTile(
                        title: Text(
                          trip['destination'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "Tanggal: ${trip['date']}\nKuota: ${trip['quota']}",
                        ),

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.search),
                              onPressed: () {
                                navKey.currentState?.push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const MatchingRequestPage(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),

                        onTap: () {
                          navKey.currentState?.pushNamed(
                            '/tripDetail',
                            arguments: trip['id'],
                          );
                        },
                      ),
                    );
                  }).toList(),

                  const SizedBox(height: 25),

                  const Text(
                    "Request Terbaru",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (requests.isEmpty)
                    const Text(
                      "Belum ada request.",
                      style: TextStyle(color: Colors.grey),
                    ),

                  ...requests.map((req) {
                    return Card(
                      child: ListTile(
                        title: Text(
                          req['item_name'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "Kategori: ${req['category']}\n"
                          "Estimasi Harga: Rp ${req['price_est']}\n"
                          "Berat: ${req['weight']}kg",
                        ),

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.travel_explore),
                              onPressed: () {
                                navKey.currentState?.push(
                                  MaterialPageRoute(
                                    builder: (_) => MatchingTripPage(
                                      requestId: req['id'],
                                      category: req['category'],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        onTap: () {
                          navKey.currentState?.pushNamed(
                            '/requestDetail',
                            arguments: req['id'],
                          );
                        },
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
    );
  }
}
