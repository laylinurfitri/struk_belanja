import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'widgets/stok_list.dart';
import 'widgets/struk_view.dart';

class StrukPage extends StatefulWidget {
  final VoidCallback onLogout;
  final String namaKasir;

  const StrukPage({super.key, required this.onLogout, required this.namaKasir});

  @override
  State<StrukPage> createState() => _StrukPageState();
}

class _StrukPageState extends State<StrukPage> {
  final _namaPembeli = TextEditingController();
  final _namaProduk = TextEditingController();
  final _harga = TextEditingController();
  final _jumlah = TextEditingController();
  DateTime _tanggal = DateTime.now();

  bool _showStruk = false;
  final List<Map<String, dynamic>> _belanjaan = [];
  final List<Map<String, dynamic>> _stokBarang = [
    {'nama': 'Buku', 'harga': 5000.0, 'stok': 50},
    {'nama': 'Pensil', 'harga': 2000.0, 'stok': 100},
    {'nama': 'Penghapus', 'harga': 1000.0, 'stok': 30},
  ];

  void _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _tanggal = picked);
  }

  void _tambahBarang() {
    String nama = _namaProduk.text.trim();
    double? hargaVal = double.tryParse(_harga.text.replaceAll(RegExp(r'[^0-9]'), ''));
    int? jumlahVal = int.tryParse(_jumlah.text);

    if (nama.isEmpty || hargaVal == null || jumlahVal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon isi semua kolom dengan benar!')),
      );
      return;
    }

    try {
      final stokItem = _stokBarang.firstWhere((item) => item['nama'].toLowerCase() == nama.toLowerCase());
      if (jumlahVal > stokItem['stok']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stok tidak cukup!')),
        );
        return;
      }

      setState(() {
        _belanjaan.add({
          'nama': stokItem['nama'],
          'harga': stokItem['harga'],
          'jumlah': jumlahVal
        });
        stokItem['stok'] -= jumlahVal;
        _namaProduk.clear();
        _harga.clear();
        _jumlah.clear();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Barang tidak ditemukan!')),
      );
    }
  }

  double get _total => _belanjaan.fold(0.0, (sum, item) => sum + item['harga'] * item['jumlah']);

  String formatRupiah(double value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Struk Belanja'),
        actions: [
          IconButton(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _namaPembeli,
              decoration: const InputDecoration(
                labelText: 'Nama Pembeli',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_month),
                const SizedBox(width: 8),
                Text(DateFormat('dd MMMM yyyy').format(_tanggal)),
                const Spacer(),
                TextButton(
                  onPressed: _pilihTanggal,
                  child: const Text('Ubah Tanggal'),
                ),
              ],
            ),
            const Divider(),
            TextField(
              controller: _namaProduk,
              decoration: const InputDecoration(labelText: 'Nama Produk', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _harga,
                    decoration: const InputDecoration(labelText: 'Harga', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _jumlah,
                    decoration: const InputDecoration(labelText: 'Jumlah', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _tambahBarang, child: const Text('Tambah Barang')),
            const Divider(),
            StokList(stokBarang: _stokBarang, onSelect: (item) {
              _namaProduk.text = item['nama'];
              _harga.text = item['harga'].toString();
            }),
            if (_showStruk)
              StrukView(
                belanjaan: _belanjaan,
                total: _total,
                formatRupiah: formatRupiah,
                namaKasir: widget.namaKasir,
                namaPembeli: _namaPembeli.text,
                tanggal: _tanggal,
              ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _belanjaan.isEmpty ? null : () => setState(() => _showStruk = !_showStruk),
              child: const Text('Lihat Struk'),
            ),
          ],
        ),
      ),
    );
  }
}
