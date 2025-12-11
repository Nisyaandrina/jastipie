import 'package:flutter/material.dart';
import '../../main.dart';
import '../../services/trip_service.dart';
import '../../services/session_manager.dart';

class CreateTripPage extends StatefulWidget {
  const CreateTripPage({super.key});

  @override
  State<CreateTripPage> createState() => _CreateTripPageState();
}

class _CreateTripPageState extends State<CreateTripPage> {
  final _formKey = GlobalKey<FormState>();
  final destinationC = TextEditingController();
  final dateC = TextEditingController();
  final quotaC = TextEditingController();

  final tripService = TripService();
  bool isLoading = false;

  @override
  void dispose() {
    destinationC.dispose();
    dateC.dispose();
    quotaC.dispose();
    super.dispose();
  }

  /// Pilih tanggal dari date picker
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2196F3),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        dateC.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  /// Simpan trip baru
  Future<void> saveTrip() async {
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

      // Cek role user (harus JASTIPER)
      final userRole = await SessionManager.instance.getUserRole();
      if (userRole != 'JASTIPER') {
        messengerKey.currentState?.showSnackBar(
          const SnackBar(
            content: Text("Hanya Jastiper yang dapat membuat trip!"),
            backgroundColor: Colors.orange,
          ),
        );
        navKey.currentState?.pop();
        return;
      }

      // Data trip
      final data = {
        'jastiper_id': userId, // ✅ Dari session
        'destination': destinationC.text.trim(),
        'date': dateC.text.trim(),
        'quota': int.tryParse(quotaC.text.trim()) ?? 0,
        'status': 'OPEN',
      };

      // Simpan ke database
      await tripService.createTrip(data);

      // Tampilkan success message
      messengerKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text("✅ Trip berhasil dibuat!"),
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
        title: const Text("Buat Trip Baru"),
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
                        'Buat trip untuk menawarkan jasa titip dari perjalanan Anda',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Destination Field
              TextFormField(
                controller: destinationC,
                decoration: const InputDecoration(
                  labelText: "Tujuan Perjalanan",
                  hintText: "Contoh: Bandung, Jakarta, Bali",
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Tujuan perjalanan wajib diisi';
                  }
                  if (value.trim().length < 3) {
                    return 'Tujuan minimal 3 karakter';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Date Field
              TextFormField(
                controller: dateC,
                decoration: const InputDecoration(
                  labelText: "Tanggal Perjalanan",
                  hintText: "Pilih tanggal",
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                  suffixIcon: Icon(Icons.arrow_drop_down),
                ),
                readOnly: true,
                onTap: () => _selectDate(context),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Tanggal perjalanan wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Quota Field
              TextFormField(
                controller: quotaC,
                decoration: const InputDecoration(
                  labelText: "Kuota Titipan",
                  hintText: "Contoh: 5",
                  prefixIcon: Icon(Icons.shopping_bag_outlined),
                  suffixText: "barang",
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Kuota wajib diisi';
                  }
                  final quota = int.tryParse(value.trim());
                  if (quota == null || quota < 1) {
                    return 'Kuota minimal 1';
                  }
                  if (quota > 20) {
                    return 'Kuota maksimal 20';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Info kuota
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
                        'Kuota akan berkurang otomatis saat booking dikonfirmasi',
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
                  onPressed: isLoading ? null : saveTrip,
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
                    isLoading ? "Menyimpan..." : "Simpan Trip",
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