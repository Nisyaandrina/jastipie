import 'package:flutter/material.dart';
import '../models/user.dart';
import 'package:jastipie/services/user_services.dart';
import '../../main.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final phoneC = TextEditingController();
  final passC = TextEditingController();
  String role = "PENITIP";

  final userService = UserService();

  Future<void> registerUser() async {
    if (nameC.text.isEmpty ||
        emailC.text.isEmpty ||
        phoneC.text.isEmpty ||
        passC.text.isEmpty) {
      messengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi")),
      );
      return;
    }

    final user = UserModel(
      name: nameC.text.trim(),
      email: emailC.text.trim(),
      password: passC.text.trim(),
      phone: phoneC.text.trim(),
      role: role,
    );

    try {
      await userService.register(user);
      messengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text("Registrasi berhasil")),
      );

      navKey.currentState?.pushReplacementNamed('/login');
    } catch (e) {
      messengerKey.currentState?.showSnackBar(
        SnackBar(content: Text("Gagal registrasi: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            TextField(
              controller: nameC,
              decoration: const InputDecoration(labelText: "Nama"),
            ),
            TextField(
              controller: emailC,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: phoneC,
              decoration: const InputDecoration(labelText: "Nomor Telepon"),
            ),
            TextField(
              controller: passC,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
            const SizedBox(height: 20),

            DropdownButtonFormField(
              initialValue: role,
              items: const [
                DropdownMenuItem(value: "PENITIP", child: Text("Penitip")),
                DropdownMenuItem(value: "JASTIPER", child: Text("Jastiper")),
              ],
              onChanged: (v) => setState(() => role = v!),
            ),

            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: registerUser,
              child: const Text("Daftar Sekarang"),
            ),

            TextButton(
              onPressed: () => navKey.currentState?.pushReplacementNamed('/login'),
              child: const Text("Sudah punya akun? Login"),
            ),
          ],
        ),
      ),
    );
  }
}
