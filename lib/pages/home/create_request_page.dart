import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../services/request_service.dart';

class CreateRequestPage extends StatefulWidget {
  const CreateRequestPage({super.key});

  @override
  State<CreateRequestPage> createState() => _CreateRequestPageState();
}

class _CreateRequestPageState extends State<CreateRequestPage> {
  final nameC = TextEditingController();
  final categoryC = TextEditingController();
  final priceC = TextEditingController();
  final weightC = TextEditingController();
  final noteC = TextEditingController();

  final requestService = RequestService();

  Future<void> saveRequest() async {
    if (nameC.text.isEmpty ||
        categoryC.text.isEmpty ||
        priceC.text.isEmpty ||
        weightC.text.isEmpty) {
      messengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text("Field wajib diisi")),
      );
      return;
    }

    final data = {
      'penitip_id': 1, // sementara (nanti pakai user login)
      'item_name': nameC.text.trim(),
      'category': categoryC.text.trim(),
      'price_est': double.tryParse(priceC.text.trim()) ?? 0,
      'weight': double.tryParse(weightC.text.trim()) ?? 0,
      'note': noteC.text.trim(),
      'status': 'PENDING'
    };

    await requestService.createRequest(data);

    messengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text("Request berhasil dibuat")),
    );

    navKey.currentState?.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Buat Request Titipan")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            TextField(
              controller: nameC,
              decoration: const InputDecoration(labelText: "Nama Barang"),
            ),
            TextField(
              controller: categoryC,
              decoration: const InputDecoration(labelText: "Kategori"),
            ),
            TextField(
              controller: priceC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Estimasi Harga (Rp)"),
            ),
            TextField(
              controller: weightC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Berat (kg)"),
            ),
            TextField(
              controller: noteC,
              decoration: const InputDecoration(labelText: "Catatan (opsional)"),
              maxLines: 2,
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: saveRequest,
              child: const Text("Simpan Request"),
            )
          ],
        ),
      ),
    );
  }
}
