import 'package:flutter/material.dart';
import '../../services/matching_service.dart';

class MatchingRequestPage extends StatefulWidget {
  const MatchingRequestPage({super.key});

  @override
  State<MatchingRequestPage> createState() => _MatchingRequestPageState();
}

class _MatchingRequestPageState extends State<MatchingRequestPage> {
  final matching = MatchingService();

  List<Map<String, dynamic>> requests = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadMatchingRequests();
  }

  Future<void> loadMatchingRequests() async {
    final data = await matching.findMatchingRequests();

    if (!mounted) return;

    setState(() {
      requests = data;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Request Cocok")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : requests.isEmpty
              ? const Center(
                  child: Text(
                    "Tidak ada request yang cocok.",
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: requests.map((req) {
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
                              req['item_name'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text("Kategori : ${req['category']}"),
                            Text("Harga Estimasi : Rp ${req['price_est']}"),
                            Text("Berat : ${req['weight']} kg"),

                            const SizedBox(height: 10),

                            const Text(
                              "Catatan:",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(req['note'] ?? "-"),

                            const SizedBox(height: 10),

                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                onPressed: () {},
                                child: const Text("Lihat Detail"),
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
