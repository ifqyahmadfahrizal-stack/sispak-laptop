import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';
import 'pengetahuan_awal.dart';

/// Akses SQLite: menyimpan basis pengetahuan dan riwayat konsultasi.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  /// Naikkan angka ini setiap kali isi pengetahuan_awal.dart diubah.
  static const versiDatabase = 1;

  Database? _db;

  Future<Database> get _database async => _db ??= await _buka();

  Future<Database> _buka() async {
    final lokasi = p.join(await getDatabasesPath(), 'sispak_laptop.db');
    return openDatabase(
      lokasi,
      version: versiDatabase,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE riwayat (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            waktu TEXT NOT NULL,
            hasil TEXT NOT NULL,
            cf REAL NOT NULL,
            jawaban TEXT NOT NULL
          )''');
        await _isiPengetahuan(db);
      },
      onUpgrade: (db, _, __) => _isiPengetahuan(db),
    );
  }

  /// Membuat ulang tabel pengetahuan; riwayat tidak ikut terhapus.
  Future<void> _isiPengetahuan(Database db) async {
    for (final t in [
      'aturan_premis',
      'aturan',
      'fakta',
      'kerusakan',
      'gejala',
    ]) {
      await db.execute('DROP TABLE IF EXISTS $t');
    }
    await db.execute(
      'CREATE TABLE gejala (kode TEXT PRIMARY KEY, nama TEXT NOT NULL)',
    );
    await db.execute(
      'CREATE TABLE fakta (kode TEXT PRIMARY KEY, nama TEXT NOT NULL)',
    );
    await db.execute(
      'CREATE TABLE kerusakan (kode TEXT PRIMARY KEY, '
      'nama TEXT NOT NULL, penyebab TEXT NOT NULL, solusi TEXT NOT NULL)',
    );
    await db.execute(
      'CREATE TABLE aturan (kode TEXT PRIMARY KEY, '
      'kesimpulan TEXT NOT NULL, cf REAL NOT NULL)',
    );
    await db.execute(
      'CREATE TABLE aturan_premis (kode_aturan TEXT NOT NULL, '
      'kode_premis TEXT NOT NULL, PRIMARY KEY (kode_aturan, kode_premis))',
    );

    final batch = db.batch();
    for (final g in daftarGejala) {
      batch.insert('gejala', {'kode': g.kode, 'nama': g.nama});
    }
    daftarFakta.forEach((kode, nama) {
      batch.insert('fakta', {'kode': kode, 'nama': nama});
    });
    for (final k in daftarKerusakan) {
      batch.insert('kerusakan', {
        'kode': k.kode,
        'nama': k.nama,
        'penyebab': k.penyebab,
        'solusi': k.solusi,
      });
    }
    for (final a in daftarAturan) {
      batch.insert('aturan', {
        'kode': a.kode,
        'kesimpulan': a.kesimpulan,
        'cf': a.cf,
      });
      for (final premis in a.premis) {
        batch.insert('aturan_premis', {
          'kode_aturan': a.kode,
          'kode_premis': premis,
        });
      }
    }
    await batch.commit(noResult: true);
  }

  Future<BasisPengetahuan> ambilPengetahuan() async {
    final db = await _database;
    final gejala = await db.query('gejala', orderBy: 'kode');
    final fakta = await db.query('fakta', orderBy: 'kode');
    final kerusakan = await db.query('kerusakan', orderBy: 'kode');
    final aturan = await db.query('aturan', orderBy: 'kode');
    final premis = await db.query('aturan_premis', orderBy: 'kode_premis');

    return BasisPengetahuan(
      gejala: [
        for (final b in gejala)
          Gejala(b['kode'] as String, b['nama'] as String),
      ],
      fakta: {for (final b in fakta) b['kode'] as String: b['nama'] as String},
      kerusakan: [
        for (final b in kerusakan)
          Kerusakan(
            b['kode'] as String,
            b['nama'] as String,
            b['penyebab'] as String,
            b['solusi'] as String,
          ),
      ],
      aturan: [
        for (final b in aturan)
          Aturan(
            b['kode'] as String,
            [
              for (final x in premis)
                if (x['kode_aturan'] == b['kode']) x['kode_premis'] as String,
            ],
            b['kesimpulan'] as String,
            (b['cf'] as num).toDouble(),
          ),
      ],
    );
  }

  Future<void> simpanRiwayat(
    String hasil,
    double cf,
    Map<String, double> jawaban,
  ) async {
    final db = await _database;
    await db.insert('riwayat', {
      'waktu': DateTime.now().toIso8601String(),
      'hasil': hasil,
      'cf': cf,
      'jawaban': jsonEncode(jawaban),
    });
  }

  Future<List<Riwayat>> ambilRiwayat() async {
    final db = await _database;
    final baris = await db.query('riwayat', orderBy: 'id DESC');
    return [
      for (final b in baris)
        Riwayat(
          id: b['id'] as int,
          waktu: DateTime.parse(b['waktu'] as String),
          hasil: b['hasil'] as String,
          cf: (b['cf'] as num).toDouble(),
          jawaban: (jsonDecode(b['jawaban'] as String) as Map<String, dynamic>)
              .map((k, v) => MapEntry(k, (v as num).toDouble())),
        ),
    ];
  }

  Future<void> hapusRiwayat(int id) async {
    final db = await _database;
    await db.delete('riwayat', where: 'id = ?', whereArgs: [id]);
  }
}
