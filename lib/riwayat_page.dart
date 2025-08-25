import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'Model/Model_transkasi.dart';

class RiwayatPage extends StatelessWidget {
  final List<Transaksi> riwayatTransaksi;

  const RiwayatPage({super.key, required this.riwayatTransaksi});

  String formatRupiah(double value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        backgroundColor: Colors.pinkAccent,
      ),
      body: riwayatTransaksi.isEmpty
          ? const Center(
              child: Text('Belum ada transaksi'),
            )
          : ListView.builder(
              itemCount: riwayatTransaksi.length,
              itemBuilder: (context, index) {
                final transaksi = riwayatTransaksi[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: ListTile(
                    title: Text(
                      'Transaksi #${transaksi.id.substring(0, 8)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('dd MMM yyyy HH:mm').format(transaksi.tanggal),
                        ),
                        Text('Pembeli: ${transaksi.namaPembeli.isEmpty ? '-' : transaksi.namaPembeli}'),
                        Text('Total: ${formatRupiah(transaksi.total)}'),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailTransaksiPage(transaksi: transaksi),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class DetailTransaksiPage extends StatelessWidget {
  final Transaksi transaksi;

  const DetailTransaksiPage({super.key, required this.transaksi});

  String formatRupiah(double value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detail Transaksi #${transaksi.id.substring(0, 8)}'),
        backgroundColor: Colors.pinkAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🛒 KASIR CANTIK',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold, color: Colors.pinkAccent),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tanggal: ${DateFormat('dd/MM/yyyy HH:mm').format(transaksi.tanggal)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Kasir:'),
                        Text(transaksi.namaKasir),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Pembeli:'),
                        Text(transaksi.namaPembeli.isEmpty ? '-' : transaksi.namaPembeli),
                      ],
                    ),
                    const Divider(height: 16),
                    ...transaksi.items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(item['nama']),
                            ),
                            Expanded(
                              flex: 2,
                              child:
                                  Text('${item['jumlah']} x ${formatRupiah(item['harga'])}'),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                formatRupiah(item['jumlah'] * item['harga']),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total:'),
                        Text(
                          formatRupiah(transaksi.total),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tunai:'),
                        Text(formatRupiah(transaksi.uangDibayar)),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Kembali:'),
                        Text(
                          formatRupiah(transaksi.kembalian),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    const Text(
                      'Terima kasih atas kunjungannya',
                      style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}