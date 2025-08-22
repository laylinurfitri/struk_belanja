import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class StrukView extends StatefulWidget {
  final List<Map<String, dynamic>> belanjaan;
  final double total;
  final String Function(double) formatRupiah;
  final String namaKasir;
  final String namaPembeli;
  final DateTime tanggal;
  final VoidCallback onSelesai;

  const StrukView({
    super.key,
    required this.belanjaan,
    required this.total,
    required this.formatRupiah,
    required this.namaKasir,
    required this.namaPembeli,
    required this.tanggal,
    required this.onSelesai,
  });

  @override
  State<StrukView> createState() => _StrukViewState();
}

class _StrukViewState extends State<StrukView> {
  final TextEditingController _uangController = TextEditingController();
  double _uangDibayar = 0;
  double _kembalian = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Struk Pembayaran'),
        backgroundColor: Colors.pinkAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              '🧾 Struk Belanja',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Kasir: ${widget.namaKasir}'),
            Text('Pembeli: ${widget.namaPembeli}'),
            Text('Tanggal: ${DateFormat('dd-MM-yyyy').format(widget.tanggal)}'),
            const Divider(height: 24),
            ...widget.belanjaan.map((item) {
              return ListTile(
                title: Text(item['nama']),
                subtitle: Text('${item['jumlah']} x ${widget.formatRupiah(item['harga'])}'),
                trailing: Text(widget.formatRupiah(item['jumlah'] * item['harga'])),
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
                  widget.formatRupiah(widget.total),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _uangController,
              decoration: InputDecoration(
                labelText: 'Uang Dibayar',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixText: 'Rp ',
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                double uang = double.tryParse(value) ?? 0;
                setState(() {
                  _uangDibayar = uang;
                  _kembalian = uang - widget.total;
                });
              },
            ),
            const SizedBox(height: 16),
            if (_uangDibayar > 0) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Uang Dibayar:'),
                  Text(widget.formatRupiah(_uangDibayar)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Kembalian:'),
                  Text(
                    widget.formatRupiah(_kembalian),
                    style: TextStyle(
                      color: _kembalian >= 0 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kembalian >= 0 ? Colors.pinkAccent : Colors.grey,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _kembalian >= 0 ? () {
                  // Cetak struk atau simpan transaksi
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('Transaksi Selesai'),
                        content: const Text('Struk berhasil dicetak. Transaksi selesai.'),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              widget.onSelesai();
                            },
                            child: const Text('OK'),
                          ),
                        ],
                      );
                    },
                  );
                } : null,
                child: const Text(
                  'Selesaikan Transaksi',
                  style: TextStyle(fontSize: 16, color: Colors.white), // Teks putih
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}