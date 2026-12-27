import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../engine/mesin_inferensi.dart';
import '../models/models.dart';
import 'hasil_page.dart';

class KonsultasiPage extends StatefulWidget {
  final BasisPengetahuan basis;
  const KonsultasiPage({super.key, required this.basis});

  @override
  State<KonsultasiPage> createState() => _KonsultasiPageState();
}

class _KonsultasiPageState extends State<KonsultasiPage> {
  final Map<String, double> _jawaban = {};
  int _indeks = 0;
  bool _memproses = false;

  Future<void> _jawab(double cf) async {
    if (_memproses) return;
    final gejala = widget.basis.gejala;
    _jawaban[gejala[_indeks].kode] = cf;

    if (_indeks < gejala.length - 1) {
      setState(() => _indeks++);
      return;
    }

    setState(() => _memproses = true);
    final hasil = MesinInferensi(widget.basis).jalankan(_jawaban);
    if (hasil.diagnosis.isNotEmpty) {
      final utama = hasil.diagnosis.first;
      try {
        await DatabaseHelper.instance.simpanRiwayat(
          utama.kerusakan.nama,
          utama.cf,
          _jawaban,
        );
      } catch (e) {
        // Hasil tetap ditampilkan walaupun riwayat gagal disimpan.
        debugPrint('Riwayat gagal disimpan: $e');
      }
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => HasilPage(basis: widget.basis, hasil: hasil),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final jumlah = widget.basis.gejala.length;
    final gejala = widget.basis.gejala[_indeks];
    final terpilih = _jawaban[gejala.kode];

    return Scaffold(
      appBar: AppBar(title: Text('Pertanyaan ${_indeks + 1} dari $jumlah')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          LinearProgressIndicator(value: (_indeks + 1) / jumlah),
          const SizedBox(height: 28),
          Text('Apakah laptopmu mengalami ini?', style: teks.bodyLarge),
          const SizedBox(height: 8),
          Text(gejala.nama, style: teks.headlineSmall),
          const SizedBox(height: 28),
          for (final pilihan in pilihanJawaban)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: terpilih == pilihan.cf
                    ? FilledButton(
                        onPressed: () => _jawab(pilihan.cf),
                        child: Text(pilihan.label),
                      )
                    : OutlinedButton(
                        onPressed: () => _jawab(pilihan.cf),
                        child: Text(pilihan.label),
                      ),
              ),
            ),
          if (_indeks > 0)
            TextButton(
              onPressed: _memproses ? null : () => setState(() => _indeks--),
              child: const Text('Kembali ke pertanyaan sebelumnya'),
            ),
        ],
      ),
    );
  }
}
