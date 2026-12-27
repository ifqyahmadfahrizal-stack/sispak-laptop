import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../engine/mesin_inferensi.dart';
import '../models/models.dart';
import 'hasil_page.dart';

class RiwayatPage extends StatefulWidget {
  final BasisPengetahuan basis;
  const RiwayatPage({super.key, required this.basis});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  List<Riwayat>? _daftar;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final daftar = await DatabaseHelper.instance.ambilRiwayat();
    if (!mounted) return;
    setState(() => _daftar = daftar);
  }

  Future<void> _hapus(int id) async {
    await DatabaseHelper.instance.hapusRiwayat(id);
    await _muat();
  }

  void _lihat(Riwayat r) {
    // Jawaban lama dijalankan ulang agar penjelasannya ikut tampil.
    final hasil = MesinInferensi(widget.basis).jalankan(r.jawaban);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HasilPage(basis: widget.basis, hasil: hasil),
      ),
    );
  }

  String _tanggal(DateTime w) {
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(w.day)}/${dua(w.month)}/${w.year} '
        '${dua(w.hour)}:${dua(w.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final daftar = _daftar;
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat konsultasi')),
      body: daftar == null
          ? const Center(child: CircularProgressIndicator())
          : daftar.isEmpty
          ? const Center(child: Text('Belum ada konsultasi tersimpan.'))
          : ListView.builder(
              itemCount: daftar.length,
              itemBuilder: (context, i) {
                final r = daftar[i];
                return ListTile(
                  title: Text(r.hasil),
                  subtitle: Text('${persen(r.cf)}, ${_tanggal(r.waktu)}'),
                  onTap: () => _lihat(r),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Hapus',
                    onPressed: () => _hapus(r.id),
                  ),
                );
              },
            ),
    );
  }
}
