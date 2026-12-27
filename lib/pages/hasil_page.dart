import 'package:flutter/material.dart';

import '../engine/mesin_inferensi.dart';
import '../models/models.dart';

String persen(double cf) => '${(cf * 100).toStringAsFixed(1)}%';

class HasilPage extends StatelessWidget {
  final BasisPengetahuan basis;
  final HasilInferensi hasil;
  const HasilPage({super.key, required this.basis, required this.hasil});

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final warna = Theme.of(context).colorScheme;

    if (hasil.diagnosis.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hasil diagnosis')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Belum ada kerusakan yang cocok dengan jawabanmu. Ulangi '
              'konsultasi jika ada gejala yang terlewat, atau hubungi teknisi.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final utama = hasil.diagnosis.first;
    final lainnya = hasil.diagnosis.skip(1).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil diagnosis')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: warna.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kemungkinan terbesar', style: teks.bodyMedium),
                  const SizedBox(height: 4),
                  Text(utama.kerusakan.nama, style: teks.headlineSmall),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: utama.cf),
                  const SizedBox(height: 8),
                  Text(
                    'Tingkat keyakinan ${persen(utama.cf)}',
                    style: teks.titleMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Penyebab', style: teks.titleMedium),
          const SizedBox(height: 4),
          Text(utama.kerusakan.penyebab),
          const SizedBox(height: 16),
          Text('Saran', style: teks.titleMedium),
          const SizedBox(height: 4),
          Text(utama.kerusakan.solusi),
          const SizedBox(height: 20),
          if (lainnya.isNotEmpty) ...[
            Text('Kemungkinan lain', style: teks.titleMedium),
            for (final d in lainnya)
              ExpansionTile(
                title: Text(d.kerusakan.nama),
                subtitle: Text(persen(d.cf)),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [Text(d.kerusakan.solusi)],
              ),
            const SizedBox(height: 12),
          ],
          ExpansionTile(
            title: const Text('Bagaimana hasil ini didapat?'),
            subtitle: Text('${hasil.langkah.length} aturan aktif'),
            children: [
              for (final l in hasil.langkah)
                ListTile(
                  title: Text(
                    '${l.aturan.kode}: JIKA '
                    '${l.aturan.premis.map(basis.namaDari).join(' DAN ')}'
                    ' MAKA ${basis.namaDari(l.aturan.kesimpulan)}',
                  ),
                  subtitle: Text(
                    'CF aturan ${l.cfAturan.toStringAsFixed(3)}, '
                    'CF gabungan ${l.cfGabungan.toStringAsFixed(3)}',
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
