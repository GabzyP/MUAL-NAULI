import 'package:flutter_test/flutter_test.dart';
import 'package:mual_nauli/core/config/supabase_config.dart';
import 'package:mual_nauli/core/utils/image_storage_utils.dart';
import 'package:mual_nauli/data/models/order_model.dart';
import 'package:mual_nauli/data/models/product_model.dart';
import 'package:mual_nauli/data/models/user_model.dart';

void main() {
  group('Supabase Models & Parsing', () {
    test('UserModel parses UUID profile and formats timestamp cleanly', () {
      final user = UserModel.fromMap({
        'id': '550e8400-e29b-41d4-a716-446655440000',
        'nama': 'Budi Tani Mual Nauli',
        'telepon': '6281234567890',
        'dibuat_pada': '2026-12-15T10:30:00Z',
      });

      expect(user.id, '550e8400-e29b-41d4-a716-446655440000');
      expect(user.firstName, 'Budi');
      expect(user.initial, 'B');
      expect(user.role, 'pengguna');
      expect(user.isAdmin, isFalse);
      expect(user.dibuatPada, isNotEmpty);

      final admin = UserModel.fromMap({
        'id': '0d6b1bff-9cb8-4977-b465-43904e90095c',
        'nama': 'fransfelix',
        'telepon': '6280000000000',
        'role': 'admin',
        'jumlah_produk': 3,
        'jumlah_pesanan': 5,
        'dibuat_pada': '2026-12-15T10:30:00Z',
      });
      expect(admin.isAdmin, isTrue);
      expect(admin.jumlahProduk, 3);
      expect(admin.jumlahPesanan, 5);
    });

    test('ProductModel parses both RPC flat rows and PostgREST embedded profiles', () {
      final fromRpc = ProductModel.fromMap({
        'id': 42,
        'pengguna_id': '550e8400-e29b-41d4-a716-446655440000',
        'nama': 'Beras Pandan Wangi',
        'kategori': 'beras',
        'satuan': 'kg',
        'harga': '15500.00',
        'stok': 20,
        'deskripsi': 'Panen segar',
        'foto': 'https://ewujgcqeznytxrbmfbwo.supabase.co/storage/v1/object/public/product-photos/u1/a.jpg',
        'dibuat_pada': '2026-12-15T10:30:00Z',
        'penjual': 'Siti Petani',
        'telepon': '6281355556666',
      });

      expect(fromRpc.id, 42);
      expect(fromRpc.harga, 15500.0);
      expect(fromRpc.penjualNama, 'Siti Petani');
      expect(fromRpc.penjualTelepon, '6281355556666');
      expect(fromRpc.isAvailable, isTrue);

      final fromEmbedded = ProductModel.fromMap({
        'id': 43,
        'pengguna_id': '550e8400-e29b-41d4-a716-446655440000',
        'nama': 'Gabah Kering',
        'kategori': 'gabah',
        'satuan': 'karung',
        'harga': 250000,
        'stok': 0,
        'dibuat_pada': '2026-12-15T10:30:00Z',
        'profiles': {
          'nama': 'Felix',
          'telepon': '6280000000000',
        },
      });

      expect(fromEmbedded.penjualNama, 'Felix');
      expect(fromEmbedded.penjualTelepon, '6280000000000');
      expect(fromEmbedded.isAvailable, isFalse);
    });

    test('OrderModel parses PostgREST joined produk & penjual relations and final statuses', () {
      final order = OrderModel.fromMap({
        'id': 10,
        'produk_id': 42,
        'pembeli_id': '11111111-1111-1111-1111-111111111111',
        'penjual_id': '22222222-2222-2222-2222-222222222222',
        'nama_pembeli': 'Pembeli Satu',
        'telepon_pembeli': '628111111111',
        'jumlah': 3,
        'harga_satuan': '15000.00',
        'total': '45000.00',
        'status': 'menunggu',
        'dibuat_pada': '2026-12-15T10:30:00Z',
        'produk': {'nama': 'Beras Pandan Wangi', 'satuan': 'kg'},
        'penjual': {'nama': 'Siti Petani'},
      });

      expect(order.produkNama, 'Beras Pandan Wangi');
      expect(order.produkSatuan, 'kg');
      expect(order.penjualNama, 'Siti Petani');
      expect(order.total, 45000.0);
      expect(order.isFinal, isFalse);

      final cancelled = OrderModel.fromMap({
        'id': 11,
        'produk_id': 42,
        'pembeli_id': '11111111-1111-1111-1111-111111111111',
        'penjual_id': '22222222-2222-2222-2222-222222222222',
        'nama_pembeli': 'Pembeli Satu',
        'telepon_pembeli': '628111111111',
        'jumlah': 1,
        'harga_satuan': 15000,
        'total': 15000,
        'status': 'dibatalkan',
        'dibuat_pada': '2026-12-15T10:30:00Z',
      });
      expect(cancelled.isFinal, isTrue);
    });
  });

  group('Supabase Storage Helpers', () {
    test('detects remote URLs and extracts product-photos object paths', () {
      const url =
          '${SupabaseConfig.url}/storage/v1/object/public/product-photos/user-123/abc123.jpg';
      expect(ImageStorageUtils.isRemoteUrl(url), isTrue);
      expect(ImageStorageUtils.isRemoteUrl('/local/uploads/a.jpg'), isFalse);
      expect(
        ImageStorageUtils.extractStorageObjectPath(url),
        'user-123/abc123.jpg',
      );
      expect(
        ImageStorageUtils.extractStorageObjectPath('https://example.com/a.jpg'),
        isNull,
      );
    });
  });
}
