import 'package:flutter/material.dart';
import 'Login_page.dart';
import 'struk_page.dart';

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
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Struk Belanja',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.pink),
      home: _isLoggedIn
          ? StrukPage(onLogout: _logout, namaKasir: _loggedUser)
          : LoginPage(onLogin: _login),
    );
  }
}
