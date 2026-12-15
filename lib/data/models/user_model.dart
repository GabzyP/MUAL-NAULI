class UserModel {
  final String id;
  final String nama;
  final String telepon;
  final String role;
  final String dibuatPada;
  final int jumlahProduk;
  final int jumlahPesanan;

  const UserModel({
    required this.id,
    required this.nama,
    required this.telepon,
    this.role = 'pengguna',
    required this.dibuatPada,
    this.jumlahProduk = 0,
    this.jumlahPesanan = 0,
  });

  bool get isAdmin => role == 'admin';

  String get firstName {
    final trimmed = nama.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initial {
    final trimmed = nama.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed.substring(0, 1).toUpperCase();
  }

  UserModel copyWith({
    String? id,
    String? nama,
    String? telepon,
    String? role,
    String? dibuatPada,
    int? jumlahProduk,
    int? jumlahPesanan,
  }) {
    return UserModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      telepon: telepon ?? this.telepon,
      role: role ?? this.role,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      jumlahProduk: jumlahProduk ?? this.jumlahProduk,
      jumlahPesanan: jumlahPesanan ?? this.jumlahPesanan,
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'].toString(),
      nama: (map['nama'] as String?) ?? '',
      telepon: (map['telepon'] as String?) ?? '',
      role: (map['role'] as String?) ?? 'pengguna',
      dibuatPada: _formatTimestamp(map['dibuat_pada']),
      jumlahProduk: _toInt(map['jumlah_produk']),
      jumlahPesanan: _toInt(map['jumlah_pesanan']),
    );
  }

  static int _toInt(Object? value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _formatTimestamp(Object? value) {
    if (value == null) return '';
    final raw = value.toString();
    final parsed = DateTime.tryParse(raw)?.toLocal();
    if (parsed == null) return raw;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${parsed.year}-${two(parsed.month)}-${two(parsed.day)} '
        '${two(parsed.hour)}:${two(parsed.minute)}';
  }
}
