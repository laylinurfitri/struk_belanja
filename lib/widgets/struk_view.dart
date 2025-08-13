import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class StrukView extends StatelessWidget {
  final List<Map<String, dynamic>> belanjaan;
  final double total;
  final String Function(double) formatRupiah;
  final String namaKasir;
  final String namaPembeli;
  final DateTime tanggal;

  const StrukView({
    super.key,
    required this.belanjaan,
    required this.total,
    required this.formatRupiah,
    required this.namaKasir,
    required this.namaPembeli,
    required this.tanggal,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(height: 32),
        const Text(
          '🧾 Struk Belanja',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text('Kasir: $namaKasir'),
        Text('Pembeli: $namaPembeli'),
        Text('Tanggal: ${DateFormat('dd-MM-yyyy').format(tanggal)}'),
        const Divider(height: 24),
        ...belanjaan.map((item) {
          return ListTile(
            title: Text(item['nama']),
            subtitle: Text('${item['jumlah']} x ${formatRupiah(item['harga'])}'),
            trailing: Text(formatRupiah(item['jumlah'] * item['harga'])),
          );
        }).toList(),
        const Divider(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Total:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              formatRupiah(total),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
}
