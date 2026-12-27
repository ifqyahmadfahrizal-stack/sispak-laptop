/// Gejala yang ditanyakan ke pengguna (kode G..).
class Gejala {
  final String kode;
  final String nama;
  const Gejala(this.kode, this.nama);
}

/// Kerusakan = kesimpulan akhir (kode K..).
class Kerusakan {
  final String kode;
  final String nama;
  final String penyebab;
  final String solusi;
  const Kerusakan(this.kode, this.nama, this.penyebab, this.solusi);
}

/// Aturan: IF semua [premis] benar THEN [kesimpulan], dengan keyakinan [cf].
/// Kesimpulan bisa berupa kerusakan (K..) atau fakta antara (F..).
class Aturan {
  final String kode;
  final List<String> premis;
  final String kesimpulan;
  final double cf;
  const Aturan(this.kode, this.premis, this.kesimpulan, this.cf);
}

/// Seluruh isi basis pengetahuan yang dibaca dari SQLite.
class BasisPengetahuan {
  final List<Gejala> gejala;
  final List<Kerusakan> kerusakan;
  final List<Aturan> aturan;

  /// Nama fakta antara, contoh: F01 -> "Suhu laptop berlebih".
  final Map<String, String> fakta;

  const BasisPengetahuan({
    required this.gejala,
    required this.kerusakan,
    required this.aturan,
    required this.fakta,
  });

  /// Mengubah kode (G/F/K) menjadi nama yang bisa dibaca pengguna.
  String namaDari(String kode) {
    for (final g in gejala) {
      if (g.kode == kode) return g.nama;
    }
    for (final k in kerusakan) {
      if (k.kode == kode) return k.nama;
    }
    return fakta[kode] ?? kode;
  }
}

/// Satu konsultasi yang tersimpan.
class Riwayat {
  final int id;
  final DateTime waktu;
  final String hasil;
  final double cf;
  final Map<String, double> jawaban;
  const Riwayat({
    required this.id,
    required this.waktu,
    required this.hasil,
    required this.cf,
    required this.jawaban,
  });
}

/// Pilihan jawaban pengguna beserta nilai CF-nya.
class PilihanJawaban {
  final String label;
  final double cf;
  const PilihanJawaban(this.label, this.cf);
}

const pilihanJawaban = <PilihanJawaban>[
  PilihanJawaban('Tidak', 0.0),
  PilihanJawaban('Kurang yakin', 0.4),
  PilihanJawaban('Cukup yakin', 0.6),
  PilihanJawaban('Yakin', 0.8),
  PilihanJawaban('Sangat yakin', 1.0),
];
