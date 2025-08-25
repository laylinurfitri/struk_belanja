import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:struk_belanja/Model/Model_transkasi.dart';
import 'widgets/stok_list.dart';
import 'widgets/struk_view.dart';

class StrukPage extends StatefulWidget {
  final VoidCallback onLogout;
  final String namaKasir;

  const StrukPage({super.key, required this.onLogout, required this.namaKasir, required Function(Transaksi p1) onTambahTransaksi});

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
  bool _isStrukSelesai = false;
  final List<Map<String, dynamic>> _belanjaan = [];
  final List<Map<String, dynamic>> _stokBarang = [
    {'nama': 'Buku', 'harga': 5000.0, 'stok': 50},
    {'nama': 'Pensil', 'harga': 2000.0, 'stok': 100},
    {'nama': 'Penghapus', 'harga': 1000.0, 'stok': 30},
    {'nama': 'Penggaris', 'harga': 9000.0, 'stok': 30},
    {'nama': 'Polpen', 'harga': 10000.0, 'stok': 30},
    {'nama': 'runcing', 'harga': 20000.0, 'stok': 30},
    {'nama': 'penghapus papan tulis','harga' : 10000.0, 'stok': 40},
    {'nama': 'boni','harga': 15000.0 ,'stok' : 20},
    {'nama': 'tokangkat ','harga' : 7000.0 , 'stok' : 30}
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
    if (_isStrukSelesai) return;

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

  InputDecoration _inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.pinkAccent, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  void _konfirmasiLogout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: const Text('Apakah anda yakin ingin keluar?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onLogout();
              },
              child: const Text('Ya'),
            ),
          ],
        );
      },
    );
  }

  void _resetTransaksi() {
    setState(() {
      _namaPembeli.clear();
      _belanjaan.clear();
      _isStrukSelesai = false;
      _showStruk = false;
      // Reset stok barang (dalam aplikasi nyata, ini tidak dilakukan karena stok sudah berkurang)
    });
  }

  void _tampilkanStruk() {
    if (_belanjaan.isEmpty) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StrukView( // Diperbaiki: strukview -> StrukView
          belanjaan: _belanjaan,
          total: _total,
          formatRupiah: formatRupiah,
          namaKasir: widget.namaKasir,
          namaPembeli: _namaPembeli.text,
          tanggal: _tanggal,
          onSelesai: () {
            setState(() {
              _isStrukSelesai = true;
            });
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Struk Belanja'),
        backgroundColor: Colors.pinkAccent,
        actions: [
          IconButton(
            onPressed: _konfirmasiLogout,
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
              decoration: _inputStyle('Nama Pembeli'),
              enabled: !_isStrukSelesai,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_month, color: Colors.pinkAccent),
                const SizedBox(width: 8),
                Text(DateFormat('dd MMMM yyyy').format(_tanggal)),
                const Spacer(),
                if (!_isStrukSelesai)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.pinkAccent,
                  ),
                  onPressed: _pilihTanggal,
                  child: const Text('Ubah Tanggal'),
                ),
              ],
            ),
            const Divider(color: Colors.black26),
            if (!_isStrukSelesai) ...[
              TextField(
                controller: _namaProduk,
                decoration: _inputStyle('Nama Produk'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _harga,
                      decoration: _inputStyle('Harga'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _jumlah,
                      decoration: _inputStyle('Jumlah'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _tambahBarang,
                  child: const Text('Tambah Barang', style: TextStyle(fontSize: 16, color: Colors.white)), // Teks putih
                ),
              ),
              const Divider(color: Colors.black26),
            ],
            StokList( // Diperbaiki: stoklist -> StokList
              stokBarang: _stokBarang,
              onSelect: _isStrukSelesai ? null : (item) {
                _namaProduk.text = item['nama'];
                _harga.text = item['harga'].toString();
              },
            ),
            const SizedBox(height: 12),
            if (_belanjaan.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  Text(
                    formatRupiah(_total),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (_belanjaan.isNotEmpty && !_isStrukSelesai)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _tampilkanStruk,
                  child: const Text(
                    'Lihat Struk & Bayar',
                    style: TextStyle(fontSize: 16, color: Colors.white), // Teks putih
                  ),
                ),
              ),
            if (_isStrukSelesai)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _resetTransaksi,
                  child: const Text(
                    'Transaksi Baru',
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