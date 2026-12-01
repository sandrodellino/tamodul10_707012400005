import 'package:flutter/material.dart';

import '../config.dart';
import '../theme.dart';

class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 16),
        const Center(
          child: CircleAvatar(
            radius: 54,
            backgroundColor: kPrimary,
            child: Icon(Icons.person, size: 64, color: Colors.white),
          ),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(profilNama,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 24),
        Card(
          child: Column(
            children: const [
              ListTile(
                leading: Icon(Icons.badge_outlined),
                title: Text('Nama'),
                subtitle: Text(profilNama),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.numbers),
                title: Text('NIM'),
                subtitle: Text(profilNim),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.school_outlined),
                title: Text('Kelas'),
                subtitle: Text(profilKelas),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text('Praktikum Pemrograman Mobile • DailyNote v1.0',
              style: TextStyle(color: Colors.grey)),
        ),
      ],
    );
  }
}
