import 'package:flutter/material.dart';
import 'package:jastipie/services/user_services.dart';
import '../models/user.dart';
import '../../main.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailC = TextEditingController();
  final passC = TextEditingController();
  final userService = UserService();

  Future<void> loginUser() async {
    final email = emailC.text.trim();
    final pass = passC.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      messengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text("Email & password wajib diisi")),
      );
      return;
    }

    final UserModel? user = await userService.login(email, pass);

    if (user == null) {
      messengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text("Email atau password salah")),
      );
      return;
    }

    /// Tidak gunakan context
    messengerKey.currentState?.showSnackBar(
      SnackBar(content: Text("Selamat datang, ${user.name}!")),
    );

    navKey.currentState?.pushReplacementNamed('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: emailC,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: passC,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: loginUser,
              child: const Text("Login"),
            ),
            TextButton(
              onPressed: () => navKey.currentState?.pushReplacementNamed('/register'),
              child: const Text("Belum punya akun? Register"),
            )
          ],
        ),
      ),
    );
  }
}
