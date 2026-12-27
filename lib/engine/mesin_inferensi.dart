import 'dart:math';

import '../models/models.dart';

/// Catatan satu aturan yang aktif, dipakai untuk fitur penjelasan.
class Langkah {
  final Aturan aturan;

  /// CF aturan = min(CF premis) x CF pakar.
  final double cfAturan;

  /// CF kesimpulan setelah digabung dengan aturan sebelumnya.
  final double cfGabungan;
  const Langkah(this.aturan, this.cfAturan, this.cfGabungan);
}

class Diagnosis {
  final Kerusakan kerusakan;
  final double cf;
  const Diagnosis(this.kerusakan, this.cf);
}

class HasilInferensi {
  /// Diurutkan dari keyakinan tertinggi.
  final List<Diagnosis> diagnosis;
  final List<Langkah> langkah;
  const HasilInferensi(this.diagnosis, this.langkah);
}

/// INFERENCE ENGINE: forward chaining + certainty factor.
class MesinInferensi {
  final BasisPengetahuan basis;
  const MesinInferensi(this.basis);

  /// [jawaban] berisi kode gejala -> CF dari pengguna (0.0 sampai 1.0).
  HasilInferensi jalankan(Map<String, double> jawaban) {
    // 1. Memori kerja diisi fakta awal dari pengguna.
    final memori = <String, double>{};
    jawaban.forEach((kode, cf) {
      if (cf > 0) memori[kode] = cf;
    });

    final langkah = <Langkah>[];
    final sisa = List<Aturan>.of(basis.aturan);

    // 2. Ulangi sampai tidak ada lagi aturan yang bisa diproses.
    while (sisa.isNotEmpty) {
      // Aturan siap bila premisnya tidak lagi menunggu hasil aturan lain.
      final menunggu = sisa.map((a) => a.kesimpulan).toSet();
      final siap = sisa.where((a) => !a.premis.any(menunggu.contains)).toList();
      if (siap.isEmpty) break; // aturan saling melingkar

      for (final aturan in siap) {
        sisa.remove(aturan);

        // 3. Aturan aktif hanya jika SEMUA premis ada di memori kerja.
        if (!aturan.premis.every(memori.containsKey)) continue;

        final cfPremis = aturan.premis.map((p) => memori[p]!).reduce(min);
        final cfAturan = cfPremis * aturan.cf;

        // 4. Gabungkan: CF = CFlama + CFbaru x (1 - CFlama).
        final lama = memori[aturan.kesimpulan] ?? 0.0;
        final gabungan = lama + cfAturan * (1 - lama);
        memori[aturan.kesimpulan] = gabungan;
        langkah.add(Langkah(aturan, cfAturan, gabungan));
      }
    }

    // 5. Ambil kesimpulan akhir (kerusakan), urutkan menurun.
    final diagnosis = [
      for (final k in basis.kerusakan)
        if (memori.containsKey(k.kode)) Diagnosis(k, memori[k.kode]!),
    ]..sort((a, b) => b.cf.compareTo(a.cf));

    return HasilInferensi(diagnosis, langkah);
  }
}
