class UserModel {
  final String id;
  final String nama;
  final String telepon;
  final String role;
  final String dibuatPada;

  const UserModel({
    required this.id,
    required this.nama,
    required this.telepon,
    this.role = 'pengguna',
    required this.dibuatPada,
  });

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
  }) {
    return UserModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      telepon: telepon ?? this.telepon,
      role: role ?? this.role,
      dibuatPada: dibuatPada ?? this.dibuatPada,
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'].toString(),
      nama: (map['nama'] as String?) ?? '',
      telepon: (map['telepon'] as String?) ?? '',
      role: (map['role'] as String?) ?? 'pengguna',
      dibuatPada: _formatTimestamp(map['dibuat_pada']),
    );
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
