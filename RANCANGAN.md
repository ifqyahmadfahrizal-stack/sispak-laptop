# Rancangan Sistem Pakar Diagnosis Kerusakan Laptop

Nilai CF di dokumen ini masih rancangan awal dan harus divalidasi pakar atau referensi.

## Pemetaan ke gambar soal

| Komponen | Letak di kode |
|---|---|
| User Interface | `lib/pages/` |
| Inference Engine | `lib/engine/mesin_inferensi.dart` |
| Knowledge Base | `lib/data/pengetahuan_awal.dart`, disimpan ke SQLite oleh `database_helper.dart` |
| Query | `konsultasi_page.dart` |
| Advice | `hasil_page.dart` |

## Gejala

| Kode | Gejala |
|---|---|
| G01 | Laptop langsung mati saat charger dicabut |
| G02 | Persentase baterai tidak bertambah saat dicas |
| G03 | Baterai atau bodi bawah laptop menggembung |
| G04 | Pengisian putus-nyambung saat kabel charger digerakkan |
| G05 | Pengisian normal bila memakai charger lain yang sesuai |
| G06 | Terdengar bunyi beep berulang saat dinyalakan |
| G07 | Laptop menyala tetapi layar tetap hitam |
| G08 | Sering muncul layar biru (blue screen) |
| G09 | Terdengar bunyi klik atau gesekan dari dalam laptop |
| G10 | Muncul pesan "No bootable device" atau sejenisnya |
| G11 | File sering rusak atau sangat lambat dibuka/disalin |
| G12 | Bodi laptop terasa sangat panas |
| G13 | Kipas berputar kencang terus-menerus |
| G14 | Laptop mati mendadak saat dipakai untuk pekerjaan berat |
| G15 | Layar bergaris atau berkedip |
| G16 | Tampilan normal saat disambungkan ke monitor eksternal |
| G17 | Beberapa tombol tidak berfungsi atau mengetik sendiri |
| G18 | Mengetik normal saat memakai keyboard eksternal |
| G19 | Muncul iklan atau program asing yang tidak pernah dipasang |
| G20 | Berhenti di logo atau restart terus sebelum masuk Windows |

## Kerusakan

| Kode | Kerusakan | Penyebab |
|---|---|---|
| K01 | Baterai rusak | Sel baterai sudah aus atau rusak sehingga tidak mampu menyimpan daya. |
| K02 | Adaptor (charger) rusak | Kabel charger putus di dalam atau keluaran dayanya tidak stabil. |
| K03 | RAM bermasalah | Keping RAM longgar, kotor, atau rusak. |
| K04 | Hard disk / SSD rusak | Media penyimpanan mengalami bad sector atau kerusakan komponen. |
| K05 | Sistem pendingin bermasalah (overheat) | Kipas berdebu, ventilasi tertutup, atau thermal paste mengering. |
| K06 | Layar LCD atau kabel fleksibel rusak | Panel LCD rusak atau kabel penghubung layar longgar/putus. |
| K07 | Keyboard rusak | Tombol kotor, terkena cairan, atau jalur keyboard putus. |
| K08 | Sistem operasi rusak atau terkena malware | File sistem Windows rusak atau ada program berbahaya. |

## Fakta antara

| Kode | Fakta |
|---|---|
| F01 | Suhu laptop berlebih |
| F02 | Ada gangguan tampilan |

## Aturan

Kolom terakhir diisi saat wawancara dengan pakar.

| Kode | JIKA | MAKA | CF rancangan | CF dari pakar |
|---|---|---|---|---|
| R01 | G12 | F01 | 0.6 |  |
| R02 | G13 | F01 | 0.5 |  |
| R03 | G07 | F02 | 0.5 |  |
| R04 | G15 | F02 | 0.8 |  |
| R05 | G01 | K01 | 0.7 |  |
| R06 | G02 | K01 | 0.4 |  |
| R07 | G03 | K01 | 0.9 |  |
| R08 | G04 | K02 | 0.6 |  |
| R09 | G02 DAN G05 | K02 | 0.8 |  |
| R10 | G06 | K03 | 0.7 |  |
| R11 | G07 | K03 | 0.3 |  |
| R12 | G08 | K03 | 0.4 |  |
| R13 | G09 | K04 | 0.8 |  |
| R14 | G10 | K04 | 0.7 |  |
| R15 | G11 | K04 | 0.6 |  |
| R16 | F01 | K05 | 0.6 |  |
| R17 | F01 DAN G14 | K05 | 0.8 |  |
| R18 | F02 | K06 | 0.4 |  |
| R19 | F02 DAN G16 | K06 | 0.8 |  |
| R20 | G17 | K07 | 0.6 |  |
| R21 | G17 DAN G18 | K07 | 0.8 |  |
| R22 | G19 | K08 | 0.7 |  |
| R23 | G20 | K08 | 0.6 |  |
| R24 | G08 | K08 | 0.3 |  |

## Rumus

- CF aturan = min(CF jawaban pada semua premis) × CF pakar
- CF gabungan = CF lama + CF baru × (1 − CF lama)

Bobot jawaban: Tidak 0; Kurang yakin 0,4; Cukup yakin 0,6; Yakin 0,8; Sangat yakin 1,0.

## Contoh hitung manual

Jawaban: G12 = 1,0; G13 = 0,8; G14 = 0,6.

| Langkah | Hitungan | Hasil |
|---|---|---|
| R01: G12 → F01 | 1,0 × 0,6 | 0,6 |
| R02: G13 → F01 | 0,8 × 0,5 = 0,4; 0,6 + 0,4 × 0,4 | 0,76 |
| R16: F01 → K05 | 0,76 × 0,6 | 0,456 |
| R17: F01 DAN G14 → K05 | min(0,76; 0,6) × 0,8 = 0,48; 0,456 + 0,48 × 0,544 | 0,71712 |

Hasil: sistem pendingin bermasalah (K05), keyakinan 71,7%.
