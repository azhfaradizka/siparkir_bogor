import 'package:flutter/material.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Riwayat Aktivitas")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildHistoryItem("Mall Botani Square", "F 1234 ABC", "04 Jan 2026", "Selesai"),
          _buildHistoryItem("Stasiun Bogor", "F 1234 ABC", "03 Jan 2026", "Selesai"),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(String loc, String plat, String date, String status) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: Colors.grey, child: Icon(Icons.history, color: Colors.white)),
        title: Text(loc),
        subtitle: Text("$date • $plat"),
        trailing: Text(status, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
      ),
    );
  }
}