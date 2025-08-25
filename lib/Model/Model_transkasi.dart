class Transaksi {
  final String id;
  final DateTime tanggal;
  final String namaPembeli;
  final String namaKasir;
  final List<Map<String, dynamic>> items;
  final double total;
  final double uangDibayar;
  final double kembalian;

  Transaksi({
    required this.id,
    required this.tanggal,
    required this.namaPembeli,
    required this.namaKasir,
    required this.items,
    required this.total,
    required this.uangDibayar,
    required this.kembalian,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tanggal': tanggal.toIso8601String(),
      'namaPembeli': namaPembeli,
      'namaKasir': namaKasir,
      'items': items,
      'total': total,
      'uangDibayar': uangDibayar,
      'kembalian': kembalian,
    };
  }

  factory Transaksi.fromMap(Map<String, dynamic> map) {
    return Transaksi(
      id: map['id'],
      tanggal: DateTime.parse(map['tanggal']),
      namaPembeli: map['namaPembeli'],
      namaKasir: map['namaKasir'],
      items: List<Map<String, dynamic>>.from(map['items']),
      total: map['total'].toDouble(),
      uangDibayar: map['uangDibayar'].toDouble(),
      kembalian: map['kembalian'].toDouble(),
    );
  }
}