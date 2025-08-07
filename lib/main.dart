// ========================== IMPORT ==========================
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const StrukApp());
}

// ====================== APP UTAMA ===========================
class StrukApp extends StatefulWidget {
  const StrukApp({super.key});

  @override
  State<StrukApp> createState() => _StrukAppState();
}

// ======================= STATE UTAMA ========================
class _StrukAppState extends State<StrukApp> {
  // =========== LOGIN ============
  bool _isLoggedIn = false;
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  // ========== STRUK DAN INPUT DATA ==========
  bool _showStruk = false;
  final _namaProduk = TextEditingController();
  final _harga = TextEditingController();
  final _jumlah = TextEditingController();
  final _namaPembeli = TextEditingController();
  final _namaKasir = TextEditingController();
  DateTime _tanggal = DateTime.now();

  final List<Map<String, dynamic>> _belanjaan = [];
  final List<Map<String, dynamic>> _stokBarang = [];

  // ========== LOGIN FUNCTION ==========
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

  // ========== LOGOUT ==========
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

  // ========== FUNGSI TAMBAH BELANJAAN ==========
  void _tambahBarang() {
    String nama = _namaProduk.text.trim();
    double? hargaVal = double.tryParse(_harga.text.replaceAll(RegExp(r'\D'), ''));
    int? jumlahVal = int.tryParse(_jumlah.text);

    if (nama.isEmpty || hargaVal == null || jumlahVal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon isi semua kolom dengan benar!')),
      );
      return;
    }

    final stok = _stokBarang.firstWhere(
      (item) => item['nama'] == nama,
      orElse: () => {},
    );

    if (stok.isEmpty || jumlahVal > stok['stok']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stok tidak cukup atau barang tidak ditemukan!')),
      );
      return;
    }

    setState(() {
      _belanjaan.add({'nama': nama, 'harga': hargaVal, 'jumlah': jumlahVal});
      stok['stok'] -= jumlahVal;
      _namaProduk.clear();
      _harga.clear();
      _jumlah.clear();
    });
  }

  // ========== TAMBAH STOK BARANG ==========
  void _tambahStokBarang() {
    showDialog(
      context: context,
      builder: (_) {
        final namaController = TextEditingController();
        final hargaController = TextEditingController();
        final stokController = TextEditingController();

        return AlertDialog(
          title: const Text('Tambah Stok Barang'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: namaController, decoration: const InputDecoration(labelText: 'Nama Produk')),
              TextField(controller: hargaController, decoration: const InputDecoration(labelText: 'Harga'), keyboardType: TextInputType.number),
              TextField(controller: stokController, decoration: const InputDecoration(labelText: 'Jumlah Stok'), keyboardType: TextInputType.number),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                final nama = namaController.text.trim();
                final harga = double.tryParse(hargaController.text);
                final stok = int.tryParse(stokController.text);

                if (nama.isNotEmpty && harga != null && stok != null) {
                  setState(() {
                    _stokBarang.add({'nama': nama, 'harga': harga, 'stok': stok});
                  });
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Data tidak valid')),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  // ========== PILIH TANGGAL ==========
  void _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _tanggal = picked);
  }

  // ========== HITUNG TOTAL ==========
  double get _total => _belanjaan.fold(0.0, (sum, item) => sum + item['harga'] * item['jumlah']);

  String formatRupiah(double value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  // ===================== BUILD APP =====================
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

  // ===================== WIDGET LOGIN =====================
  Widget _buildLoginPage() {
    return Column(
      children: [
        TextField(controller: _usernameController, decoration: const InputDecoration(labelText: 'Username')),
        const SizedBox(height: 10),
        TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: _login, child: const Text('Login')),
      ],
    );
  }

  // ===================== WIDGET STRUK PAGE =====================
  Widget _buildStrukPage() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // === Input Nama Pembeli dan Kasir ===
          TextField(controller: _namaPembeli, decoration: const InputDecoration(labelText: 'Nama Pembeli', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          TextField(controller: _namaKasir, decoration: const InputDecoration(labelText: 'Nama Kasir', border: OutlineInputBorder())),
          const SizedBox(height: 12),

          // === Tanggal ===
          Row(
            children: [
              const Icon(Icons.calendar_month, color: Colors.pink),
              const SizedBox(width: 8),
              Text(DateFormat('dd MMMM yyyy').format(_tanggal)),
              const Spacer(),
              TextButton(onPressed: _pilihTanggal, child: const Text('Ubah Tanggal'))
            ],
          ),
          const Divider(),

          // === Input Barang ===
          TextField(controller: _namaProduk, decoration: const InputDecoration(labelText: 'Nama Produk', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _harga,
                  decoration: const InputDecoration(labelText: 'Harga', border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _jumlah,
                  decoration: const InputDecoration(labelText: 'Jumlah', border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: _tambahBarang, child: const Text('Tambah Barang')),
          ElevatedButton(
            onPressed: _belanjaan.isEmpty ? null : () => setState(() => _showStruk = !_showStruk),
            child: const Text('Struk'),
          ),
          const Divider(),

          // === Tampilkan Stok Barang ===
          const Text('📦 Daftar Stok Barang', style: TextStyle(fontWeight: FontWeight.bold)),
          ListView.builder(
            shrinkWrap: true,
            itemCount: _stokBarang.length,
            itemBuilder: (_, index) {
              final item = _stokBarang[index];
              return ListTile(
                title: Text('${item['nama']}'),
                subtitle: Text('Stok: ${item['stok']} | Harga: ${formatRupiah(item['harga'])}'),
              );
            },
          ),
          ElevatedButton(onPressed: _tambahStokBarang, child: const Text('Tambah Stok')),

          // === STRUK BELANJA ===
          if (_showStruk) ...[
            const Divider(thickness: 2),
            const Text('🧾 Struk Belanja', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('Kasir: ${_namaKasir.text}'),
            Text('Pembeli: ${_namaPembeli.text}'),
            Text('Tanggal: ${DateFormat('dd-MM-yyyy').format(_tanggal)}'),
            const Divider(),
            ListView.builder(
              shrinkWrap: true,
              itemCount: _belanjaan.length,
              itemBuilder: (_, index) {
                final item = _belanjaan[index];
                return ListTile(
                  title: Text(item['nama']),
                  subtitle: Text('${item['jumlah']} x ${formatRupiah(item['harga'])}'),
                  trailing: Text(formatRupiah(item['jumlah'] * item['harga'])),
                );
              },
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(formatRupiah(_total), style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ]
        ],
      ),
    );
  }
}