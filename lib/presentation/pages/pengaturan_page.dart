import 'package:flutter/material.dart';

class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        automaticallyImplyLeading: false,
      ),
      body: const Center(
        child: Text(
          'Halaman Pengaturan',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}

