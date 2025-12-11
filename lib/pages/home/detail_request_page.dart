import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../services/request_service.dart';
import '../home/matching_trip_page.dart';

class DetailRequestPage extends StatefulWidget {
  final int requestId;

  const DetailRequestPage({super.key, required this.requestId});

  @override
  State<DetailRequestPage> createState() => _DetailRequestPageState();
}

class _DetailRequestPageState extends State<DetailRequestPage> {
  final requestService = RequestService();

  Map<String, dynamic>? request;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadRequestDetail();
  }

  Future<void> loadRequestDetail() async {
    final data = await requestService.getRequestById(widget.requestId);

    if (!mounted) return;

    setState(() {
      request = data;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Request"),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : request == null
              ? const Center(child: Text("Request tidak ditemukan."))
              : Padding(
                  padding: const EdgeInsets.all(20),
                  child: ListView(
                    children: [
                      /// Judul
                      Text(
                        request!['item_name'],
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text("Kategori: ${request!['category']}",
                          style: const TextStyle(fontSize: 16)),
                      Text("Estimasi Harga: Rp ${request!['price_est']}",
                          style: const TextStyle(fontSize: 16)),
                      Text("Berat: ${request!['weight']} kg",
                          style: const TextStyle(fontSize: 16)),
                      Text("Status: ${request!['status']}",
                          style: const TextStyle(fontSize: 16)),

                      const SizedBox(height: 20),

                      ElevatedButton.icon(
                        onPressed: () {
                          navKey.currentState?.push(
                            MaterialPageRoute(
                              builder: (_) => MatchingTripPage(
                                requestId: request!['id'],
                                category: request!['category'],
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.travel_explore),
                        label: const Text("Lihat Trip Cocok"),
                      ),
                    ],
                  ),
                ),
    );
  }
}
