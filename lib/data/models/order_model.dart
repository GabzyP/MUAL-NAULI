class OrderModel {
  final int id;
  final int produkId;
  final String pembeliId;
  final String penjualId;
  final String namaPembeli;
  final String teleponPembeli;
  final int jumlah;
  final double hargaSatuan;
  final double total;
  final String status;
  final String dibuatPada;
  final String produkNama;
  final String produkSatuan;
  final String penjualNama;

  const OrderModel({
    required this.id,
    required this.produkId,
    required this.pembeliId,
    required this.penjualId,
    required this.namaPembeli,
    required this.teleponPembeli,
    required this.jumlah,
    required this.hargaSatuan,
    required this.total,
    required this.status,
    required this.dibuatPada,
    this.produkNama = '',
    this.produkSatuan = 'kg',
    this.penjualNama = '',
  });

  bool get isFinal => status == 'selesai' || status == 'dibatalkan';

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    final produk = map['produk'] is Map
        ? Map<String, dynamic>.from(map['produk'] as Map)
        : null;
    final penjual = map['penjual'] is Map
        ? Map<String, dynamic>.from(map['penjual'] as Map)
        : null;

    return OrderModel(
      id: _toInt(map['id']),
      produkId: _toInt(map['produk_id']),
      pembeliId: map['pembeli_id'].toString(),
      penjualId: map['penjual_id'].toString(),
      namaPembeli: (map['nama_pembeli'] as String?) ?? '',
      teleponPembeli: (map['telepon_pembeli'] as String?) ?? '',
      jumlah: _toInt(map['jumlah']),
      hargaSatuan: _toDouble(map['harga_satuan']),
      total: _toDouble(map['total']),
      status: (map['status'] as String?) ?? 'menunggu',
      dibuatPada: (map['dibuat_pada'] ?? '').toString(),
      produkNama: (map['produk_nama'] as String?) ??
          (produk?['nama'] as String?) ??
          '',
      produkSatuan: (map['produk_satuan'] as String?) ??
          (produk?['satuan'] as String?) ??
          'kg',
      penjualNama: (map['penjual_nama'] as String?) ??
          (penjual?['nama'] as String?) ??
          '',
    );
  }

  static int _toInt(Object? value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
