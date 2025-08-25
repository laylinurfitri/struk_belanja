import 'package:flutter/material.dart';
import 'Login_page.dart';
import 'struk_page.dart';
import 'riwayat_page.dart';
import 'profil_page.dart';
import 'Model/Model_transkasi.dart';

void main() {
  runApp(const StrukApp());
}

class StrukApp extends StatefulWidget {
  const StrukApp({super.key});

  @override
  State<StrukApp> createState() => _StrukAppState();
}

class _StrukAppState extends State<StrukApp> {
  bool _isLoggedIn = false;
  String _loggedUser = "";
  final List<Transaksi> _riwayatTransaksi = [];

  void _login(String username) {
    setState(() {
      _isLoggedIn = true;
      _loggedUser = username;
    });
  }

  void _logout() {
    setState(() {
      _isLoggedIn = false;
      _loggedUser = "";
      _riwayatTransaksi.clear();
    });
  }

  void _tambahTransaksi(Transaksi transaksi) {
    setState(() {
      _riwayatTransaksi.add(transaksi);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kasir Cantik',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.pink),
      home: _isLoggedIn
          ? MainPage(
              onLogout: _logout,
              namaKasir: _loggedUser,
              riwayatTransaksi: _riwayatTransaksi,
              onTambahTransaksi: _tambahTransaksi,
            )
          : LoginPage(onLogin: _login),
    );
  }
}

class MainPage extends StatefulWidget {
  final VoidCallback onLogout;
  final String namaKasir;
  final List<Transaksi> riwayatTransaksi;
  final Function(Transaksi) onTambahTransaksi;

  const MainPage({
    super.key,
    required this.onLogout,
    required this.namaKasir,
    required this.riwayatTransaksi,
    required this.onTambahTransaksi,
  });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  static List<Widget> _buildPages(
    BuildContext context, {
    required String namaKasir,
    required VoidCallback onLogout,
    required List<Transaksi> riwayatTransaksi,
    required Function(Transaksi) onTambahTransaksi,
  }) {
    return [
      StrukPage(
        onLogout: onLogout,
        namaKasir: namaKasir,
        onTambahTransaksi: onTambahTransaksi,
      ),
      RiwayatPage(riwayatTransaksi: riwayatTransaksi),
      ProfilPage(
        namaKasir: namaKasir,
        onLogout: onLogout,
      ),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildPages(
        context,
        namaKasir: widget.namaKasir,
        onLogout: widget.onLogout,
        riwayatTransaksi: widget.riwayatTransaksi,
        onTambahTransaksi: widget.onTambahTransaksi,
      )[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.point_of_sale),
            label: 'Transaksi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.pinkAccent,
        onTap: _onItemTapped,
      ),
    );
  }
}