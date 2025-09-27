import 'package:flutter/material.dart';

class TentangPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tentang Aplikasi'), backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset('assets/img/sansgit.jpg', width: 120),
            ),
            SizedBox(height: 24),
            Text(
              'Aplikasi Kampusku',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Aplikasi ini dibuat untuk mengelola data mahasiswa. '
              'Fitur yang tersedia meliputi melihat data, menambahkan data, dan informasi kampus.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              'Pengembang:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('Santo Evorius'),
            Text('Politeknik Negeri Bali'),
          ],
        ),
      ),
    );
  }
}
