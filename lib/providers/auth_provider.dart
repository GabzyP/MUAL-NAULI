import 'package:flutter/foundation.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  UserModel? _currentUser;
  List<UserModel> _adminUsers = [];
  bool _isInitialized = false;
  bool _isLoading = false;
  bool _isLoadingAdminUsers = false;
  String? _flashMessage;

  AuthProvider({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository();

  UserModel? get currentUser => _currentUser;
  List<UserModel> get adminUsers => _adminUsers;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  bool get isLoadingAdminUsers => _isLoadingAdminUsers;
  String? get flashMessage => _flashMessage;

  void setFlash(String message) {
    _flashMessage = message;
    notifyListeners();
  }

  void clearFlash() {
    if (_flashMessage != null) {
      _flashMessage = null;
      notifyListeners();
    }
  }

  Future<void> restoreSession() async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await _authRepository.getCurrentUser();
    } catch (_) {
      _currentUser = null;
    } finally {
      _isInitialized = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserModel> login({
    required String identifier,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await _authRepository.login(
        identifier: identifier,
        password: password,
      );
      _currentUser = user;
      _flashMessage = null;
      return user;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserModel> register({
    required String nama,
    required String telepon,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await _authRepository.register(
        nama: nama,
        telepon: telepon,
        password: password,
      );
      _currentUser = user;
      _flashMessage = null;
      return user;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserModel> updateProfile({
    required String nama,
    required String telepon,
  }) async {
    final user = _currentUser;
    if (user == null) {
      throw const AuthException('Silakan masuk terlebih dahulu.');
    }
    _isLoading = true;
    notifyListeners();
    try {
      final updated = await _authRepository.updateProfile(
        userId: user.id,
        nama: nama,
        telepon: telepon,
      );
      _currentUser = updated;
      return updated;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAdminUsers({String query = ''}) async {
    if (!isAdmin) {
      _adminUsers = [];
      notifyListeners();
      return;
    }
    _isLoadingAdminUsers = true;
    notifyListeners();
    try {
      _adminUsers = await _authRepository.adminListUsers(query: query);
    } finally {
      _isLoadingAdminUsers = false;
      notifyListeners();
    }
  }

  Future<UserModel> adminUpdateUserProfile({
    required String targetUserId,
    required String nama,
    required String telepon,
  }) async {
    final updated = await _authRepository.adminUpdateUserProfile(
      targetUserId: targetUserId,
      nama: nama,
      telepon: telepon,
    );
    if (_currentUser?.id == updated.id) {
      _currentUser = updated;
    }
    await loadAdminUsers();
    return updated;
  }

  Future<bool> adminDeleteUserAccount({required String targetUserId}) async {
    final deleted = await _authRepository.adminDeleteUserAccount(
      targetUserId: targetUserId,
    );
    if (deleted) {
      await loadAdminUsers();
    }
    return deleted;
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
    } finally {
      _currentUser = null;
      _adminUsers = [];
      _flashMessage = null;
      notifyListeners();
    }
  }
}
