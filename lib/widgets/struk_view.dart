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
  bool _transaksiSelesai = false;

  Widget _buildStrukBukti() {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              '🛒 KASIR CANTIK',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Tanggal: ${DateFormat('dd/MM/yyyy HH:mm').format(widget.tanggal)}',
              style: const TextStyle(fontSize: 12),
            ),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Kasir:'),
                Text(widget.namaKasir),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Pembeli:'),
                Text(widget.namaPembeli.isEmpty ? '-' : widget.namaPembeli),
              ],
            ),
            const Divider(height: 16),
            ...widget.belanjaan.map((item) {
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
                      child: Text('${item['jumlah']} x ${widget.formatRupiah(item['harga'])}'),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        widget.formatRupiah(item['jumlah'] * item['harga']),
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
                  widget.formatRupiah(widget.total),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tunai:'),
                Text(widget.formatRupiah(_uangDibayar)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Kembali:'),
                Text(
                  widget.formatRupiah(_kembalian),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_transaksiSelesai ? 'Bukti Transaksi' : 'Struk Pembayaran'),
        backgroundColor: Colors.pinkAccent,
      ),
      body: _transaksiSelesai
          ? SingleChildScrollView(
              child: Column(
                children: [
                  _buildStrukBukti(),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pinkAccent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          widget.onSelesai();
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'Kembali ke Menu Utama',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            )
          : SingleChildScrollView(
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
                      onPressed: _kembalian >= 0
                          ? () {
                              setState(() {
                                _transaksiSelesai = true;
                              });
                            }
                          : null,
                      child: const Text(
                        'Selesaikan Transaksi',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}