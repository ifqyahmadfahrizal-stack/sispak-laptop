import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import 'konsultasi_page.dart';
import 'pengetahuan_page.dart';
import 'riwayat_page.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  late final Future<BasisPengetahuan> _basis = DatabaseHelper.instance
      .ambilPengetahuan();

  void _buka(Widget halaman) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => halaman));
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Sistem Pakar Laptop')),
      body: FutureBuilder<BasisPengetahuan>(
        future: _basis,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Gagal membuka data: ${snapshot.error}'));
          }
          final basis = snapshot.data;
          if (basis == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Laptopmu bermasalah?', style: teks.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Jawab ${basis.gejala.length} pertanyaan tentang gejalanya. '
                'Aplikasi akan memperkirakan kerusakan dan memberi saran.',
                style: teks.bodyLarge,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => _buka(KonsultasiPage(basis: basis)),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Mulai konsultasi'),
                ),
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Riwayat konsultasi'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _buka(RiwayatPage(basis: basis)),
              ),
              ListTile(
                leading: const Icon(Icons.menu_book),
                title: const Text('Basis pengetahuan'),
                subtitle: Text(
                  '${basis.kerusakan.length} kerusakan, '
                  '${basis.aturan.length} aturan',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _buka(PengetahuanPage(basis: basis)),
              ),
              const SizedBox(height: 24),
              Text(
                'Hasil diagnosis adalah perkiraan awal, bukan pengganti '
                'pemeriksaan teknisi.',
                style: teks.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }
}
