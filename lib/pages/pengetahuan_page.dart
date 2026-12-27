import 'package:flutter/material.dart';

import '../models/models.dart';

class PengetahuanPage extends StatelessWidget {
  final BasisPengetahuan basis;
  const PengetahuanPage({super.key, required this.basis});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Basis pengetahuan'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Gejala'),
              Tab(text: 'Kerusakan'),
              Tab(text: 'Aturan'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              children: [
                for (final g in basis.gejala)
                  ListTile(leading: Text(g.kode), title: Text(g.nama)),
              ],
            ),
            ListView(
              children: [
                for (final k in basis.kerusakan)
                  ListTile(
                    leading: Text(k.kode),
                    title: Text(k.nama),
                    subtitle: Text(k.penyebab),
                  ),
              ],
            ),
            ListView(
              children: [
                for (final a in basis.aturan)
                  ListTile(
                    leading: Text(a.kode),
                    title: Text(
                      'JIKA ${a.premis.map(basis.namaDari).join(' DAN ')}'
                      ' MAKA ${basis.namaDari(a.kesimpulan)}',
                    ),
                    subtitle: Text('CF pakar ${a.cf}'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
