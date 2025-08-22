import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class StokList extends StatelessWidget {
  final List<Map<String, dynamic>> stokBarang;
  final Function(Map<String, dynamic>)? onSelect;

  const StokList({
    super.key,
    required this.stokBarang,
    this.onSelect,
  });

  String formatRupiah(double value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Column(
        children: stokBarang.map((item) {
          return ListTile(
            title: Text(item['nama']),
            subtitle: Text(
              'Stok: ${item['stok']} | Harga: ${formatRupiah(item['harga'])}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.add_shopping_cart),
              onPressed: onSelect != null ? () => onSelect!(item) : null,
            ),
          );
        }).toList(),
      ),
    );
  }
}