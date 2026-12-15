import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../../core/utils/category_utils.dart';
import '../../core/utils/image_storage_utils.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import 'auth_repository.dart';

class ProductRepository {
  final sb.SupabaseClient? _clientOverride;

  ProductRepository({sb.SupabaseClient? client}) : _clientOverride = client;

  sb.SupabaseClient get _client =>
      _clientOverride ?? sb.Supabase.instance.client;

  UserModel _requireAuthenticatedUser(UserModel? actor) {
    if (actor == null) {
      throw const UnauthorizedException(
        'Silakan masuk terlebih dahulu untuk mengelola produk.',
      );
    }
    return actor;
  }

  /// Mengambil daftar katalog produk publik via RPC `search_catalog` (ter-index di Postgres).
  Future<List<ProductModel>> getCatalog({
    String kategori = 'semua',
    String query = '',
  }) async {
    final rows = await _client.rpc(
      'search_catalog',
      params: {
        'p_kategori': CategoryUtils.isValid(kategori) ? kategori : 'semua',
        'p_query': query.trim(),
      },
    );

    return (rows as List)
        .map((row) => ProductModel.fromMap(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  /// Mengambil daftar produk milik pengguna (atau semua produk jika Admin).
  Future<List<ProductModel>> getUserProducts(UserModel? actor) async {
    final user = _requireAuthenticatedUser(actor);
    var query = _client.from('produk').select(
          'id, pengguna_id, nama, kategori, satuan, harga, stok, deskripsi, foto, dibuat_pada, '
          'profiles!produk_pengguna_id_fkey(nama, telepon)',
        );
    if (!user.isAdmin) {
      query = query.eq('pengguna_id', user.id);
    }
    final rows = await query
        .order('dibuat_pada', ascending: false)
        .order('id', ascending: false);

    return (rows as List)
        .map((row) => ProductModel.fromMap(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<ProductModel?> getById(int productId) async {
    final row = await _client
        .from('produk')
        .select(
          'id, pengguna_id, nama, kategori, satuan, harga, stok, deskripsi, foto, dibuat_pada, '
          'profiles!produk_pengguna_id_fkey(nama, telepon)',
        )
        .eq('id', productId)
        .maybeSingle();

    if (row == null) return null;
    return ProductModel.fromMap(Map<String, dynamic>.from(row));
  }

  /// Menghitung total produk milik pengguna (atau semua produk jika Admin) untuk Dashboard.
  Future<int> countUserProducts(UserModel? actor) async {
    final user = _requireAuthenticatedUser(actor);
    final query = _client.from('produk').count(sb.CountOption.exact);
    if (user.isAdmin) {
      return query;
    }
    return query.eq('pengguna_id', user.id);
  }

  Future<int> createProduct({
    required UserModel? actor,
    required String nama,
    required String kategori,
    required String satuan,
    required double harga,
    required int stok,
    String? deskripsi,
    String? foto,
  }) async {
    final user = _requireAuthenticatedUser(actor);
    final trimmedNama = nama.trim();
    final trimmedSatuan = satuan.trim();
    final trimmedDeskripsi = deskripsi?.trim();

    if (trimmedNama.isEmpty ||
        trimmedNama.length > 160 ||
        !CategoryUtils.isValid(kategori) ||
        trimmedSatuan.isEmpty ||
        trimmedSatuan.length > 30 ||
        harga < 0 ||
        stok < 0) {
      throw const ValidationException('Periksa kembali data produk.');
    }

    try {
      final inserted = await _client
          .from('produk')
          .insert({
            'pengguna_id': user.id,
            'nama': trimmedNama,
            'kategori': kategori,
            'satuan': trimmedSatuan,
            'harga': harga,
            'stok': stok,
            'deskripsi':
                (trimmedDeskripsi == null || trimmedDeskripsi.isEmpty)
                    ? null
                    : trimmedDeskripsi,
            'foto': (foto == null || foto.trim().isEmpty) ? null : foto,
          })
          .select('id')
          .single();

      return (inserted['id'] as num).toInt();
    } on sb.PostgrestException catch (e) {
      throw ValidationException('Gagal menyimpan produk: ${e.message}');
    }
  }

  Future<void> updateProduct({
    required UserModel? actor,
    required int productId,
    required String nama,
    required String kategori,
    required String satuan,
    required double harga,
    required int stok,
    String? deskripsi,
    String? newFotoPath,
  }) async {
    final user = _requireAuthenticatedUser(actor);
    final trimmedNama = nama.trim();
    final trimmedSatuan = satuan.trim();
    final trimmedDeskripsi = deskripsi?.trim();

    if (trimmedNama.isEmpty ||
        trimmedNama.length > 160 ||
        !CategoryUtils.isValid(kategori) ||
        trimmedSatuan.isEmpty ||
        trimmedSatuan.length > 30 ||
        harga < 0 ||
        stok < 0) {
      throw const ValidationException('Periksa kembali data produk.');
    }

    final existing = await _client
        .from('produk')
        .select('id, pengguna_id, foto')
        .eq('id', productId)
        .maybeSingle();

    if (existing == null) {
      throw const ValidationException('Produk tidak ditemukan.');
    }

    if (!user.isAdmin && existing['pengguna_id'].toString() != user.id) {
      throw const UnauthorizedException(
        'Akses ditolak. Anda hanya dapat mengubah produk milik Anda sendiri.',
      );
    }

    final oldFoto = existing['foto'] as String?;
    final values = <String, Object?>{
      'nama': trimmedNama,
      'kategori': kategori,
      'satuan': trimmedSatuan,
      'harga': harga,
      'stok': stok,
      'deskripsi':
          (trimmedDeskripsi == null || trimmedDeskripsi.isEmpty)
              ? null
              : trimmedDeskripsi,
    };

    if (newFotoPath != null && newFotoPath.trim().isNotEmpty) {
      values['foto'] = newFotoPath;
    }

    try {
      var updateQuery = _client.from('produk').update(values).eq('id', productId);
      if (!user.isAdmin) {
        updateQuery = updateQuery.eq('pengguna_id', user.id);
      }
      await updateQuery;

      if (newFotoPath != null &&
          newFotoPath.trim().isNotEmpty &&
          oldFoto != null &&
          oldFoto != newFotoPath) {
        await ImageStorageUtils.deleteImageIfExists(oldFoto, client: _client);
      }
    } on sb.PostgrestException catch (e) {
      throw ValidationException('Gagal memperbarui produk: ${e.message}');
    }
  }

  Future<void> deleteProduct({
    required UserModel? actor,
    required int productId,
  }) async {
    final user = _requireAuthenticatedUser(actor);
    final existing = await _client
        .from('produk')
        .select('pengguna_id, foto')
        .eq('id', productId)
        .maybeSingle();

    if (existing == null) {
      throw const ValidationException('Produk tidak ditemukan.');
    }
    if (!user.isAdmin && existing['pengguna_id'].toString() != user.id) {
      throw const UnauthorizedException(
        'Akses ditolak. Anda hanya dapat menghapus produk milik Anda sendiri.',
      );
    }

    final oldFoto = existing['foto'] as String?;
    var deleteQuery = _client.from('produk').delete().eq('id', productId);
    if (!user.isAdmin) {
      deleteQuery = deleteQuery.eq('pengguna_id', user.id);
    }
    await deleteQuery;

    await ImageStorageUtils.deleteImageIfExists(oldFoto, client: _client);
  }
}
