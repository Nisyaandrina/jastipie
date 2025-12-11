import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../services/trip_service.dart';

class CreateTripPage extends StatefulWidget {
  const CreateTripPage({super.key});

  @override
  State<CreateTripPage> createState() => _CreateTripPageState();
}

class _CreateTripPageState extends State<CreateTripPage> {
  final destinationC = TextEditingController();
  final dateC = TextEditingController();
  final quotaC = TextEditingController();

  final tripService = TripService();

  Future<void> saveTrip() async {
    if (destinationC.text.isEmpty ||
        dateC.text.isEmpty ||
        quotaC.text.isEmpty) {
      messengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi")),
      );
      return;
    }

    final data = {
      'jastiper_id': 1, // sementara (nanti pakai user yang login)
      'destination': destinationC.text.trim(),
      'date': dateC.text.trim(),
      'quota': int.tryParse(quotaC.text.trim()) ?? 0,
      'status': 'OPEN',
    };

    await tripService.createTrip(data);

    messengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text("Trip berhasil dibuat")),
    );

    navKey.currentState?.pop(); // kembali ke halaman sebelumnya
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Buat Trip Baru")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            TextField(
              controller: destinationC,
              decoration: const InputDecoration(
                labelText: "Tujuan Perjalanan",
              ),
            ),
            TextField(
              controller: dateC,
              decoration: const InputDecoration(
                labelText: "Tanggal (YYYY-MM-DD)",
              ),
            ),
            TextField(
              controller: quotaC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Kuota Titipan",
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: saveTrip,
              child: const Text("Simpan Trip"),
            )
          ],
        ),
      ),
    );
  }
}
