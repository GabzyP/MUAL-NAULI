import 'package:flutter/foundation.dart';
import '../data/models/order_model.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/order_repository.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepository _orderRepository;

  List<OrderModel> _orders = [];
  int _pendingOrdersCount = 0;
  bool _isLoading = false;

  OrderProvider({OrderRepository? orderRepository})
      : _orderRepository = orderRepository ?? OrderRepository();

  List<OrderModel> get orders => _orders;
  int get pendingOrdersCount => _pendingOrdersCount;
  bool get isLoading => _isLoading;

  Future<void> loadOrders(UserModel? actor) async {
    if (actor == null) {
      _orders = [];
      _pendingOrdersCount = 0;
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      _orders = await _orderRepository.getOrdersForUser(actor);
      _pendingOrdersCount = _orders
          .where(
            (o) =>
                (actor.isAdmin || o.penjualId == actor.id) &&
                o.status == 'menunggu',
          )
          .length;
    } catch (_) {
      // Pertahankan data terakhir jika koneksi terputus sementara
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPendingCount(UserModel? actor) async {
    if (actor == null) {
      _pendingOrdersCount = 0;
      notifyListeners();
      return;
    }
    try {
      _pendingOrdersCount = await _orderRepository.countPendingOrders(actor);
    } catch (_) {
      // Abaikan sementara jika offline
    }
    notifyListeners();
  }

  Future<int> createOrder({
    required UserModel buyer,
    required int productId,
    required int jumlah,
  }) async {
    final id = await _orderRepository.createOrder(
      buyer: buyer,
      productId: productId,
      jumlah: jumlah,
    );
    await loadOrders(buyer);
    return id;
  }

  Future<bool> updateOrderStatus({
    required UserModel? actor,
    required int orderId,
    required String newStatus,
  }) async {
    if (actor == null) {
      throw const UnauthorizedException(
        'Silakan masuk terlebih dahulu untuk mengubah status pesanan.',
      );
    }
    final changed = await _orderRepository.updateStatus(
      actor: actor,
      orderId: orderId,
      newStatus: newStatus,
    );
    if (changed) {
      await loadOrders(actor);
    }
    return changed;
  }

  void clear() {
    _orders = [];
    _pendingOrdersCount = 0;
    notifyListeners();
  }
}
