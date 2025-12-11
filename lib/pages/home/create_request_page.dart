import 'package:flutter/material.dart';
import '../../main.dart';
import '../../services/request_service.dart';
import '../../services/session_manager.dart';

class CreateRequestPage extends StatefulWidget {
  const CreateRequestPage({super.key});

  @override
  State<CreateRequestPage> createState() => _CreateRequestPageState();
}

class _CreateRequestPageState extends State<CreateRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final nameC = TextEditingController();
  final categoryC = TextEditingController();
  final priceC = TextEditingController();
  final weightC = TextEditingController();
  final noteC = TextEditingController();

  final requestService = RequestService();
  bool isLoading = false;

  // List kategori untuk dropdown
  final List<String> categories = [
    'Fashion',
    'Food',
    'Electronics',
    'Books',
    'Cosmetics',
    'Toys',
    'Sports',
    'Other',
  ];

  String selectedCategory = 'Fashion';

  @override
  void initState() {
    super.initState();
    categoryC.text = selectedCategory;
  }

  @override
  void dispose() {
    nameC.dispose();
    categoryC.dispose();
    priceC.dispose();
    weightC.dispose();
    noteC.dispose();
    super.dispose();
  }

  /// Simpan request baru
  Future<void> saveRequest() async {
    // Validasi form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => isLoading = true);

    try {
      // ✅ Ambil user ID dari session (BUKAN hardcode!)
      final userId = await SessionManager.instance.getUserId();

      // Cek apakah user sudah login
      if (userId == null) {
        messengerKey.currentState?.showSnackBar(
          const SnackBar(
            content: Text("Sesi login berakhir. Silakan login kembali."),
            backgroundColor: Colors.red,
          ),
        );
        
        // Redirect ke login
        navKey.currentState?.pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
        return;
      }

      // Cek role user (harus PENITIP)
      final userRole = await SessionManager.instance.getUserRole();
      if (userRole != 'PENITIP') {
        messengerKey.currentState?.showSnackBar(
          const SnackBar(
            content: Text("Hanya Penitip yang dapat membuat request!"),
            backgroundColor: Colors.orange,
          ),
        );
        navKey.currentState?.pop();
        return;
      }

      // Data request
      final data = {
        'penitip_id': userId, // ✅ Dari session
        'item_name': nameC.text.trim(),
        'category': selectedCategory,
        'price_est': double.tryParse(priceC.text.trim()) ?? 0,
        'weight': double.tryParse(weightC.text.trim()) ?? 0,
        'note': noteC.text.trim(),
        'status': 'PENDING'
      };

      // Simpan ke database
      await requestService.createRequest(data);

      // Tampilkan success message
      messengerKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text("✅ Request berhasil dibuat!"),
          backgroundColor: Colors.green,
        ),
      );

      // Kembali ke halaman sebelumnya
      navKey.currentState?.pop();

    } catch (e) {
      messengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Buat Request Titipan"),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Info card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.info_outline,
                      color: Color(0xFF2196F3),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Buat request untuk barang yang ingin Anda titipkan',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Nama Barang Field
              TextFormField(
                controller: nameC,
                decoration: const InputDecoration(
                  labelText: "Nama Barang",
                  hintText: "Contoh: Baju Batik",
                  prefixIcon: Icon(Icons.shopping_bag_outlined),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama barang wajib diisi';
                  }
                  if (value.trim().length < 3) {
                    return 'Nama barang minimal 3 karakter';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Kategori Dropdown
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  labelText: "Kategori",
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: categories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      selectedCategory = newValue;
                      categoryC.text = newValue;
                    });
                  }
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Kategori wajib dipilih';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Estimasi Harga Field
              TextFormField(
                controller: priceC,
                decoration: const InputDecoration(
                  labelText: "Estimasi Harga",
                  hintText: "Contoh: 150000",
                  prefixIcon: Icon(Icons.attach_money),
                  prefixText: "Rp ",
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Estimasi harga wajib diisi';
                  }
                  final price = double.tryParse(value.trim());
                  if (price == null || price < 1000) {
                    return 'Harga minimal Rp 1.000';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Berat Field
              TextFormField(
                controller: weightC,
                decoration: const InputDecoration(
                  labelText: "Berat Barang",
                  hintText: "Contoh: 0.5",
                  prefixIcon: Icon(Icons.scale_outlined),
                  suffixText: "kg",
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Berat barang wajib diisi';
                  }
                  final weight = double.tryParse(value.trim());
                  if (weight == null || weight <= 0) {
                    return 'Berat harus lebih dari 0';
                  }
                  if (weight > 20) {
                    return 'Berat maksimal 20 kg';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Catatan Field
              TextFormField(
                controller: noteC,
                decoration: const InputDecoration(
                  labelText: "Catatan (Opsional)",
                  hintText: "Contoh: Ukuran L, warna hitam",
                  prefixIcon: Icon(Icons.note_outlined),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),

              const SizedBox(height: 24),

              // Info estimasi
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 20,
                      color: Colors.orange,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Harga dan detail akan dibicarakan langsung dengan Jastiper',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : saveRequest,
                  icon: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.check),
                  label: Text(
                    isLoading ? "Menyimpan..." : "Simpan Request",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Cancel Button
              SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: isLoading
                      ? null
                      : () => navKey.currentState?.pop(),
                  icon: const Icon(Icons.close),
                  label: const Text("Batal"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}