import 'package:flutter_test/flutter_test.dart';
import 'package:sispak_laptop/data/pengetahuan_awal.dart';
import 'package:sispak_laptop/engine/mesin_inferensi.dart';
import 'package:sispak_laptop/models/models.dart';

const basis = BasisPengetahuan(
  gejala: daftarGejala,
  kerusakan: daftarKerusakan,
  aturan: daftarAturan,
  fakta: daftarFakta,
);

void main() {
  const mesin = MesinInferensi(basis);

  test('Tanpa gejala, tidak ada diagnosis', () {
    expect(mesin.jalankan({'G01': 0.0}).diagnosis.isEmpty, true);
  });

  test('Overheat lewat fakta antara F01 (contoh hitung manual)', () {
    final h = mesin.jalankan({'G12': 1.0, 'G13': 0.8, 'G14': 0.6});
    expect(h.diagnosis.first.kerusakan.kode, 'K05');
    expect(h.diagnosis.first.cf, closeTo(0.71712, 0.00001));
    expect(h.langkah.map((l) => l.aturan.kode).join(','), 'R01,R02,R16,R17');
  });

  test('Aturan AND tidak aktif bila satu premis tidak ada', () {
    expect(mesin.jalankan({'G05': 1.0}).diagnosis.isEmpty, true);
    expect(mesin.jalankan({'G16': 1.0}).diagnosis.isEmpty, true);
  });

  test('Setiap kerusakan bisa menjadi diagnosis utama', () {
    const kasus = <String, List<String>>{
      'K01': ['G01', 'G02', 'G03'],
      'K02': ['G02', 'G04', 'G05'],
      'K03': ['G06', 'G07', 'G08'],
      'K04': ['G09', 'G10', 'G11'],
      'K05': ['G12', 'G13', 'G14'],
      'K06': ['G15', 'G16'],
      'K07': ['G17', 'G18'],
      'K08': ['G19', 'G20'],
    };
    kasus.forEach((kode, gejala) {
      final h = mesin.jalankan({for (final g in gejala) g: 1.0});
      expect(h.diagnosis.first.kerusakan.kode, kode);
    });
  });

  test('Semua kode di aturan terdaftar dan CF antara 0 dan 1', () {
    final kode = {
      ...daftarGejala.map((g) => g.kode),
      ...daftarKerusakan.map((k) => k.kode),
      ...daftarFakta.keys,
    };
    for (final a in daftarAturan) {
      expect(kode.containsAll([...a.premis, a.kesimpulan]), true);
      expect(a.cf > 0 && a.cf <= 1, true);
    }
    final dipakai = daftarAturan.expand((a) => a.premis).toSet();
    expect(daftarGejala.every((g) => dipakai.contains(g.kode)), true);
  });

  test('Semua gejala dipilih: CF tidak melebihi 1', () {
    final h = mesin.jalankan({for (final g in daftarGejala) g.kode: 1.0});
    expect(h.langkah.length, 24);
    expect(h.diagnosis.length, 8);
    expect(h.diagnosis.every((d) => d.cf <= 1), true);
  });
}
