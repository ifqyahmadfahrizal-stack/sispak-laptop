import '../models/models.dart';

/// BASIS PENGETAHUAN AWAL
///
/// PENTING: nilai CF di bawah adalah RANCANGAN AWAL. Cocokkan dulu dengan
/// pakar (teknisi/laboran) atau jurnal, lalu ubah angkanya di sini.
/// Setelah mengubah, naikkan `versiDatabase` di database_helper.dart.

const daftarGejala = <Gejala>[
  Gejala('G01', 'Laptop langsung mati saat charger dicabut'),
  Gejala('G02', 'Persentase baterai tidak bertambah saat dicas'),
  Gejala('G03', 'Baterai atau bodi bawah laptop menggembung'),
  Gejala('G04', 'Pengisian putus-nyambung saat kabel charger digerakkan'),
  Gejala('G05', 'Pengisian normal bila memakai charger lain yang sesuai'),
  Gejala('G06', 'Terdengar bunyi beep berulang saat dinyalakan'),
  Gejala('G07', 'Laptop menyala tetapi layar tetap hitam'),
  Gejala('G08', 'Sering muncul layar biru (blue screen)'),
  Gejala('G09', 'Terdengar bunyi klik atau gesekan dari dalam laptop'),
  Gejala('G10', 'Muncul pesan "No bootable device" atau sejenisnya'),
  Gejala('G11', 'File sering rusak atau sangat lambat dibuka/disalin'),
  Gejala('G12', 'Bodi laptop terasa sangat panas'),
  Gejala('G13', 'Kipas berputar kencang terus-menerus'),
  Gejala('G14', 'Laptop mati mendadak saat dipakai untuk pekerjaan berat'),
  Gejala('G15', 'Layar bergaris atau berkedip'),
  Gejala('G16', 'Tampilan normal saat disambungkan ke monitor eksternal'),
  Gejala('G17', 'Beberapa tombol tidak berfungsi atau mengetik sendiri'),
  Gejala('G18', 'Mengetik normal saat memakai keyboard eksternal'),
  Gejala('G19', 'Muncul iklan atau program asing yang tidak pernah dipasang'),
  Gejala('G20', 'Berhenti di logo atau restart terus sebelum masuk Windows'),
];

/// Fakta antara: disimpulkan mesin inferensi, tidak ditanyakan ke pengguna.
const daftarFakta = <String, String>{
  'F01': 'Suhu laptop berlebih',
  'F02': 'Ada gangguan tampilan',
};

const daftarKerusakan = <Kerusakan>[
  Kerusakan(
    'K01',
    'Baterai rusak',
    'Sel baterai sudah aus atau rusak sehingga tidak mampu menyimpan daya.',
    'Ganti baterai dengan tipe yang sesuai. Jika baterai menggembung, matikan '
        'laptop, cabut charger, jangan dipakai, ditekan, atau ditusuk, lalu '
        'bawa ke teknisi.',
  ),
  Kerusakan(
    'K02',
    'Adaptor (charger) rusak',
    'Kabel charger putus di dalam atau keluaran dayanya tidak stabil.',
    'Hentikan pemakaian charger yang kabelnya terkelupas atau panas. Ganti '
        'dengan charger yang tegangan dan arusnya sesuai label laptop. Jika '
        'tetap putus-nyambung, minta teknisi memeriksa port pengisian.',
  ),
  Kerusakan(
    'K03',
    'RAM bermasalah',
    'Keping RAM longgar, kotor, atau rusak.',
    'Jalankan Windows Memory Diagnostic. Dalam keadaan mati dan tanpa '
        'charger, lepas RAM, bersihkan pin kuningannya, lalu pasang kembali. '
        'Jika tetap bermasalah, ganti RAM. Bila belum terbiasa membongkar '
        'laptop, serahkan ke teknisi.',
  ),
  Kerusakan(
    'K04',
    'Hard disk / SSD rusak',
    'Media penyimpanan mengalami bad sector atau kerusakan komponen.',
    'Segera cadangkan data penting. Periksa kondisi disk dengan CrystalDiskInfo. '
        'Jika statusnya Caution atau Bad, ganti dengan SSD baru lalu pasang '
        'ulang sistem operasi.',
  ),
  Kerusakan(
    'K05',
    'Sistem pendingin bermasalah (overheat)',
    'Kipas berdebu, ventilasi tertutup, atau thermal paste mengering.',
    'Pakai laptop di permukaan keras dan rata. Bersihkan debu pada kipas dan '
        'ventilasi, lalu ganti thermal paste. Jika kipas tidak berputar, '
        'ganti kipasnya.',
  ),
  Kerusakan(
    'K06',
    'Layar LCD atau kabel fleksibel rusak',
    'Panel LCD rusak atau kabel penghubung layar longgar/putus.',
    'Gunakan monitor eksternal untuk sementara. Minta teknisi memeriksa '
        'kabel fleksibel lebih dulu karena lebih murah, baru panel LCD.',
  ),
  Kerusakan(
    'K07',
    'Keyboard rusak',
    'Tombol kotor, terkena cairan, atau jalur keyboard putus.',
    'Bersihkan sela tombol saat laptop mati. Gunakan keyboard eksternal '
        'untuk sementara. Jika tidak membaik, ganti modul keyboard.',
  ),
  Kerusakan(
    'K08',
    'Sistem operasi rusak atau terkena malware',
    'File sistem Windows rusak atau ada program berbahaya.',
    'Pindai dengan antivirus dan hapus program asing. Jika Windows gagal '
        'masuk, coba Startup Repair. Bila tetap gagal, cadangkan data lalu '
        'pasang ulang Windows.',
  ),
];

const daftarAturan = <Aturan>[
  // Fakta antara
  Aturan('R01', ['G12'], 'F01', 0.6),
  Aturan('R02', ['G13'], 'F01', 0.5),
  Aturan('R03', ['G07'], 'F02', 0.5),
  Aturan('R04', ['G15'], 'F02', 0.8),
  // K01 Baterai
  Aturan('R05', ['G01'], 'K01', 0.7),
  Aturan('R06', ['G02'], 'K01', 0.4),
  Aturan('R07', ['G03'], 'K01', 0.9),
  // K02 Adaptor
  Aturan('R08', ['G04'], 'K02', 0.6),
  Aturan('R09', ['G02', 'G05'], 'K02', 0.8),
  // K03 RAM
  Aturan('R10', ['G06'], 'K03', 0.7),
  Aturan('R11', ['G07'], 'K03', 0.3),
  Aturan('R12', ['G08'], 'K03', 0.4),
  // K04 Hard disk / SSD
  Aturan('R13', ['G09'], 'K04', 0.8),
  Aturan('R14', ['G10'], 'K04', 0.7),
  Aturan('R15', ['G11'], 'K04', 0.6),
  // K05 Pendingin
  Aturan('R16', ['F01'], 'K05', 0.6),
  Aturan('R17', ['F01', 'G14'], 'K05', 0.8),
  // K06 Layar
  Aturan('R18', ['F02'], 'K06', 0.4),
  Aturan('R19', ['F02', 'G16'], 'K06', 0.8),
  // K07 Keyboard
  Aturan('R20', ['G17'], 'K07', 0.6),
  Aturan('R21', ['G17', 'G18'], 'K07', 0.8),
  // K08 Sistem operasi
  Aturan('R22', ['G19'], 'K08', 0.7),
  Aturan('R23', ['G20'], 'K08', 0.6),
  Aturan('R24', ['G08'], 'K08', 0.3),
];
