import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../models/order_model.dart';
import '../models/user_model.dart';
import 'auth_repository.dart';

class OrderRepository {
  final sb.SupabaseClient? _clientOverride;

  OrderRepository({sb.SupabaseClient? client}) : _clientOverride = client;

  sb.SupabaseClient get _client =>
      _clientOverride ?? sb.Supabase.instance.client;

  /// Membuat pesanan secara atomik di PostgreSQL via RPC `create_order_atomic`.
  Future<int> createOrder({
    required UserModel buyer,
    required int productId,
    required int jumlah,
  }) async {
    if (jumlah < 1) {
      throw const ValidationException(
        'Jumlah pesanan melebihi stok atau tidak valid.',
      );
    }

    try {
      final result = await _client.rpc(
        'create_order_atomic',
        params: {
          'p_produk_id': productId,
          'p_jumlah': jumlah,
        },
      );
      return (result as num).toInt();
    } on sb.PostgrestException catch (e) {
      throw ValidationException(
        e.message.isNotEmpty
            ? e.message
            : 'Jumlah pesanan melebihi stok atau tidak valid.',
      );
    }
  }

  /// Mengambil daftar pesanan yang terkait dengan pengguna (sebagai pembeli maupun penjual).
  Future<List<OrderModel>> getOrdersForUser(UserModel actor) async {
    final rows = await _client
        .from('pesanan')
        .select(
          'id, produk_id, pembeli_id, penjual_id, nama_pembeli, telepon_pembeli, '
          'jumlah, harga_satuan, total, status, dibuat_pada, '
          'produk!pesanan_produk_id_fkey(nama, satuan), '
          'penjual:profiles!pesanan_penjual_id_fkey(nama)',
        )
        .or('pembeli_id.eq.${actor.id},penjual_id.eq.${actor.id}')
        .order('dibuat_pada', ascending: false)
        .order('id', ascending: false);

    return (rows as List)
        .map((row) => OrderModel.fromMap(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  /// Menghitung jumlah pesanan masuk berstatus 'menunggu' untuk produk milik pengguna.
  /// Memanfaatkan partial index `pesanan_penjual_menunggu_idx`.
  Future<int> countPendingOrders(UserModel? actor) async {
    if (actor == null) {
      throw const UnauthorizedException(
        'Silakan masuk terlebih dahulu untuk melihat statistik pesanan.',
      );
    }
    return _client
        .from('pesanan')
        .count(sb.CountOption.exact)
        .eq('penjual_id', actor.id)
        .eq('status', 'menunggu');
  }

  /// Mengubah status pesanan secara atomik via RPC `update_order_status_atomic`.
  /// Hanya penjual produk yang dapat mengubah status; pembatalan mengembalikan stok 1x.
  Future<bool> updateStatus({
    required UserModel? actor,
    required int orderId,
    required String newStatus,
  }) async {
    if (actor == null) {
      throw const UnauthorizedException(
        'Silakan masuk terlebih dahulu untuk mengubah status pesanan.',
      );
    }

    const allowed = ['diproses', 'selesai', 'dibatalkan'];
    if (!allowed.contains(newStatus)) return false;

    try {
      final result = await _client.rpc(
        'update_order_status_atomic',
        params: {
          'p_order_id': orderId,
          'p_new_status': newStatus,
        },
      );
      return result == true;
    } on sb.PostgrestException catch (e) {
      throw UnauthorizedException(
        e.message.isNotEmpty
            ? e.message
            : 'Tidak dapat mengubah status pesanan.',
      );
    }
  }
}
