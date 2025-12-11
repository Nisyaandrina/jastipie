import 'package:flutter/material.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Aktivitas")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: Icon(Icons.check_circle, color: Colors.green),
            title: Text("Booking Diterima"),
            subtitle: Text("Trip ke Bandung • 12 Jan 2025"),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.pending_actions, color: Colors.orange),
            title: Text("Menunggu Konfirmasi"),
            subtitle: Text("Request Tas • 10 Jan 2025"),
          ),
        ],
      ),
    );
  }
}
