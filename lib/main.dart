import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const StrukApp());
}

class StrukApp extends StatefulWidget {
  const StrukApp({super.key});

  @override
  State<StrukApp> createState() => _StrukAppState();
}

class _StrukAppState extends State<StrukApp> {
  // Login State
  bool _isLoggedIn = false;
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  // Struk State
  bool _showStruk = false;
  final _namaProduk = TextEditingController();
  final _harga = TextEditingController();
  final _jumlah = TextEditingController();
  final _namaPembeli = TextEditingController();
  final _namaKasir = TextEditingController();
  DateTime _tanggal = DateTime.now();

  final List<Map<String, dynamic>> _belanjaan = [];
  final List<Map<String, dynamic>> _stokBarang = [
    {'nama': 'Buku', 'harga': 5000.0, 'stok': 50},
    {'nama': 'Pensil', 'harga': 2000.0, 'stok': 100},
    {'nama': 'Penghapus', 'harga': 1000.0, 'stok': 30},
  ];

  // Login Function
  void _login() {
    String user = _usernameController.text.trim();
    String pass = _passwordController.text.trim();
    if ((user == 'admin' || user == 'kasir') && pass == '123') {
      setState(() {
        _isLoggedIn = true;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username atau Password salah')),
      );
    }
  }

  // Logout Function
  void _logout() {
    setState(() {
      _isLoggedIn = false;
      _showStruk = false;
      _usernameController.clear();
      _passwordController.clear();
      _namaKasir.clear();
      _namaPembeli.clear();
      _belanjaan.clear();
    });
  }

  // Add Item Function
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

  // Add Stock Function - FIXED VERSION
  void _tambahStokBarang() {
  // Pastikan kita memiliki context yang valid
  final navigator = Navigator.of(context);
  final scaffold = ScaffoldMessenger.of(context);
  
  final namaController = TextEditingController();
  final hargaController = TextEditingController();
  final stokController = TextEditingController();

  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Tambah Stok Barang'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Barang',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hargaController,
                decoration: const InputDecoration(
                  labelText: 'Harga',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stokController,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Stok',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => navigator.pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final nama = namaController.text.trim();
              final hargaText = hargaController.text.trim();
              final stokText = stokController.text.trim();

              // Validasi input
              if (nama.isEmpty || hargaText.isEmpty || stokText.isEmpty) {
                scaffold.showSnackBar(
                  const SnackBar(content: Text('Semua field harus diisi!')),
                );
                return;
              }

              final harga = double.tryParse(hargaText);
              final stok = int.tryParse(stokText);

              if (harga == null || stok == null) {
                scaffold.showSnackBar(
                  const SnackBar(content: Text('Format angka tidak valid!')),
                );
                return;
              }

              // Tambahkan ke stok
              setState(() {
                _stokBarang.add({
                  'nama': nama,
                  'harga': harga,
                  'stok': stok,
                });
              });

              navigator.pop();
              scaffold.showSnackBar(
                SnackBar(content: Text('$nama berhasil ditambahkan!')),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      );
    },
  );
}

  // Date Picker
  void _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _tanggal = picked);
  }

  // Helper Functions
  double get _total => _belanjaan.fold(0.0, (sum, item) => sum + item['harga'] * item['jumlah']);

  String formatRupiah(double value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Struk Belanja',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Arial',
        scaffoldBackgroundColor: _isLoggedIn
            ? const Color.fromARGB(255, 255, 240, 250)
            : const Color.fromARGB(255, 255, 230, 240),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.pinkAccent,
          foregroundColor: Colors.white,
        ),
        primarySwatch: Colors.pink,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: Text(_isLoggedIn ? 'Struk Belanja 💸' : 'Login'),
          actions: _isLoggedIn
              ? [
                  IconButton(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                    tooltip: 'Logout',
                  ),
                ]
              : null,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: _isLoggedIn ? _buildStrukPage() : _buildLoginPage(),
        ),
      ),
    );
  }

  Widget _buildLoginPage() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextField(
          controller: _usernameController,
          decoration: const InputDecoration(
            labelText: 'Username',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Password',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _login,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
          ),
          child: const Text('Login'),
        ),
      ],
    );
  }

  Widget _buildStrukPage() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Input Pembeli dan Kasir
          TextField(
            controller: _namaPembeli,
            decoration: const InputDecoration(
              labelText: 'Nama Pembeli',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _namaKasir,
            decoration: const InputDecoration(
              labelText: 'Nama Kasir',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          // Tanggal
          Row(
            children: [
              const Icon(Icons.calendar_month, color: Colors.pink),
              const SizedBox(width: 8),
              Text(DateFormat('dd MMMM yyyy').format(_tanggal)),
              const Spacer(),
              TextButton(
                onPressed: _pilihTanggal,
                child: const Text('Ubah Tanggal'),
              ),
            ],
          ),
          const Divider(height: 24),

          // Input Barang
          TextField(
            controller: _namaProduk,
            decoration: const InputDecoration(
              labelText: 'Nama Produk',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _harga,
                  decoration: const InputDecoration(
                    labelText: 'Harga',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _jumlah,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _tambahBarang,
                  child: const Text('Tambah Barang'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _belanjaan.isEmpty
                      ? null
                      : () => setState(() => _showStruk = !_showStruk),
                  child: const Text('Lihat Struk'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _tambahStokBarang,
            icon: const Icon(Icons.add),
            label: const Text('Tambah Stok Barang'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pinkAccent,
              foregroundColor: Colors.white,
            ),
          ),
          const Divider(height: 32),

          // Daftar Stok Barang
          const Text(
            '📦 Daftar Stok Barang',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: _stokBarang.map((item) => ListTile(
                  title: Text(item['nama']),
                  subtitle: Text(
                    'Stok: ${item['stok']} | Harga: ${formatRupiah(item['harga'])}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_shopping_cart),
                    onPressed: () {
                      _namaProduk.text = item['nama'];
                      _harga.text = item['harga'].toString();
                      setState(() {});
                    },
                  ),
                )).toList(),
              ),
            ),
          ),

          // Struk Belanja
          if (_showStruk) ...[
            const Divider(height: 32),
            const Text(
              '🧾 Struk Belanja',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Kasir: ${_namaKasir.text}'),
            Text('Pembeli: ${_namaPembeli.text}'),
            Text('Tanggal: ${DateFormat('dd-MM-yyyy').format(_tanggal)}'),
            const Divider(height: 24),
            ..._belanjaan.map((item) => ListTile(
              title: Text(item['nama']),
              subtitle: Text('${item['jumlah']} x ${formatRupiah(item['harga'])}'),
              trailing: Text(formatRupiah(item['jumlah'] * item['harga'])),
            )).toList(),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  formatRupiah(_total),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}