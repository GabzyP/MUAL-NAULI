class ProductModel {
  final int id;
  final String penggunaId;
  final String nama;
  final String kategori;
  final String satuan;
  final double harga;
  final int stok;
  final String? deskripsi;
  final String? foto;
  final String dibuatPada;
  final String penjualNama;
  final String penjualTelepon;

  const ProductModel({
    required this.id,
    required this.penggunaId,
    required this.nama,
    required this.kategori,
    required this.satuan,
    required this.harga,
    required this.stok,
    this.deskripsi,
    this.foto,
    required this.dibuatPada,
    this.penjualNama = '',
    this.penjualTelepon = '',
  });

  bool get isAvailable => stok > 0;

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    final profile = map['profiles'] is Map
        ? Map<String, dynamic>.from(map['profiles'] as Map)
        : null;

    return ProductModel(
      id: _toInt(map['id']),
      penggunaId: map['pengguna_id'].toString(),
      nama: (map['nama'] as String?) ?? '',
      kategori: (map['kategori'] as String?) ?? 'beras',
      satuan: (map['satuan'] as String?) ?? 'kg',
      harga: _toDouble(map['harga']),
      stok: _toInt(map['stok']),
      deskripsi: map['deskripsi'] as String?,
      foto: map['foto'] as String?,
      dibuatPada: (map['dibuat_pada'] ?? '').toString(),
      penjualNama:
          (map['penjual'] as String?) ?? (profile?['nama'] as String?) ?? '',
      penjualTelepon:
          (map['telepon'] as String?) ?? (profile?['telepon'] as String?) ?? '',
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
