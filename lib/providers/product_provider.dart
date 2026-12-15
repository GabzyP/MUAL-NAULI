import 'package:flutter/foundation.dart';
import '../data/models/product_model.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/product_repository.dart';

class ProductProvider extends ChangeNotifier {
  final ProductRepository _productRepository;

  List<ProductModel> _catalogProducts = [];
  List<ProductModel> _myProducts = [];
  String _selectedCategory = 'semua';
  String _searchQuery = '';
  int _totalProductsCount = 0;
  bool _isLoadingCatalog = false;
  bool _isLoadingMyProducts = false;

  ProductProvider({ProductRepository? productRepository})
      : _productRepository = productRepository ?? ProductRepository();

  List<ProductModel> get catalogProducts => _catalogProducts;
  List<ProductModel> get myProducts => _myProducts;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  int get totalProductsCount => _totalProductsCount;
  bool get isLoadingCatalog => _isLoadingCatalog;
  bool get isLoadingMyProducts => _isLoadingMyProducts;

  Future<void> loadCatalog({String? kategori, String? query}) async {
    if (kategori != null) {
      _selectedCategory = kategori;
    }
    if (query != null) {
      _searchQuery = query;
    }
    _isLoadingCatalog = true;
    notifyListeners();
    try {
      _catalogProducts = await _productRepository.getCatalog(
        kategori: _selectedCategory,
        query: _searchQuery,
      );
    } catch (_) {
      // Pertahankan daftar terakhir jika jaringan terputus sementara
    } finally {
      _isLoadingCatalog = false;
      notifyListeners();
    }
  }

  Future<void> setCategory(String kategori) async {
    await loadCatalog(kategori: kategori);
  }

  Future<void> setSearchQuery(String query) async {
    await loadCatalog(query: query);
  }

  Future<void> loadMyProducts(UserModel? actor) async {
    if (actor == null) {
      _myProducts = [];
      _totalProductsCount = 0;
      notifyListeners();
      return;
    }
    _isLoadingMyProducts = true;
    notifyListeners();
    try {
      _myProducts = await _productRepository.getUserProducts(actor);
      _totalProductsCount = _myProducts.length;
    } catch (_) {
      // Pertahankan daftar terakhir jika jaringan terputus sementara
    } finally {
      _isLoadingMyProducts = false;
      notifyListeners();
    }
  }

  Future<void> loadDashboardCount(UserModel? actor) async {
    if (actor == null) {
      _totalProductsCount = 0;
      notifyListeners();
      return;
    }
    try {
      _totalProductsCount = await _productRepository.countUserProducts(actor);
    } catch (_) {
      // Abaikan sementara jika offline
    }
    notifyListeners();
  }

  Future<ProductModel?> getProductById(int productId) {
    return _productRepository.getById(productId);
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
    if (actor == null) {
      throw const UnauthorizedException(
        'Silakan masuk terlebih dahulu untuk menambah produk.',
      );
    }
    final id = await _productRepository.createProduct(
      actor: actor,
      nama: nama,
      kategori: kategori,
      satuan: satuan,
      harga: harga,
      stok: stok,
      deskripsi: deskripsi,
      foto: foto,
    );
    await loadCatalog();
    await loadMyProducts(actor);
    return id;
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
    if (actor == null) {
      throw const UnauthorizedException(
        'Silakan masuk terlebih dahulu untuk mengubah produk.',
      );
    }
    await _productRepository.updateProduct(
      actor: actor,
      productId: productId,
      nama: nama,
      kategori: kategori,
      satuan: satuan,
      harga: harga,
      stok: stok,
      deskripsi: deskripsi,
      newFotoPath: newFotoPath,
    );
    await loadCatalog();
    await loadMyProducts(actor);
  }

  Future<void> deleteProduct({
    required UserModel? actor,
    required int productId,
  }) async {
    if (actor == null) {
      throw const UnauthorizedException(
        'Silakan masuk terlebih dahulu untuk menghapus produk.',
      );
    }
    await _productRepository.deleteProduct(
      actor: actor,
      productId: productId,
    );
    await loadCatalog();
    await loadMyProducts(actor);
  }

  void clearUserState() {
    _myProducts = [];
    _totalProductsCount = 0;
    notifyListeners();
  }
}
