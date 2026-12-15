import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/mual_nauli_app_bar.dart';
import '../data/models/product_model.dart';
import '../data/models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';
import 'admin_users_screen.dart';
import 'dashboard_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'my_products_screen.dart';
import 'order_create_screen.dart';
import 'orders_screen.dart';
import 'product_form_screen.dart';
import 'profile_screen.dart';
import 'register_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;

  Future<void> _openRegister() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
    if (!mounted) return;
    if (result == 'registered') {
      final user = context.read<AuthProvider>().currentUser;
      setState(() {
        _selectedIndex = 1; // Arahkan ke Dashboard agar bisa langsung berjualan
      });
      await context.read<ProductProvider>().loadCatalog();
      if (mounted && user != null) {
        await Future.wait([
          context.read<ProductProvider>().loadMyProducts(user),
          context.read<OrderProvider>().loadOrders(user),
        ]);
      }
    } else if (result == 'go_login') {
      setState(() {
        _selectedIndex = 1; // Tab Masuk untuk tamu
      });
    }
  }

  Future<void> _handleLoginSuccess(UserModel user) async {
    setState(() {
      _selectedIndex = 1; // Tab Dashboard
    });
    await context.read<ProductProvider>().loadCatalog();
    if (!mounted) return;
    await Future.wait([
      context.read<ProductProvider>().loadMyProducts(user),
      context.read<OrderProvider>().loadOrders(user),
    ]);
  }

  Future<void> _openAdminUsers() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAdmin) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
    );
    if (!mounted) return;
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      await Future.wait([
        context.read<ProductProvider>().loadDashboardCount(user),
        context.read<OrderProvider>().loadPendingCount(user),
        auth.loadAdminUsers(),
      ]);
    }
  }

  Future<void> _openProfile() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
    if (!mounted) return;
    if (result == 'logged_out') {
      await _handleLogout();
    }
  }

  Future<void> _handleLogout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    context.read<ProductProvider>().clearUserState();
    context.read<OrderProvider>().clear();
    setState(() {
      _selectedIndex = 0;
    });
    await context.read<ProductProvider>().loadCatalog();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Anda telah keluar.')),
    );
  }

  Future<void> _openProductForm({ProductModel? existingProduct}) async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      auth.setFlash('Silakan masuk terlebih dahulu.');
      setState(() {
        _selectedIndex = 1;
      });
      return;
    }

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(existingProduct: existingProduct),
      ),
    );
    if (saved == true && mounted) {
      final user = context.read<AuthProvider>().currentUser;
      await Future.wait([
        context.read<ProductProvider>().loadCatalog(),
        context.read<ProductProvider>().loadMyProducts(user),
      ]);
      if (mounted && user != null) {
        setState(() {
          _selectedIndex = 2; // Kembali ke Produk Saya setelah simpan
        });
      }
    }
  }

  Future<void> _openOrderCreate(ProductModel product) async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      auth.setFlash('Silakan masuk terlebih dahulu.');
      setState(() {
        _selectedIndex = 1;
      });
      return;
    }

    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => OrderCreateScreen(product: product),
      ),
    );
    if (!mounted) return;
    if (result == 'need_login') {
      setState(() {
        _selectedIndex = 1;
      });
    } else if (result == 'created') {
      final user = context.read<AuthProvider>().currentUser;
      if (user != null) {
        await context.read<OrderProvider>().loadOrders(user);
        if (!mounted) return;
        setState(() {
          _selectedIndex = 3; // Tab Pesanan
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (!auth.isInitialized) {
      return const Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.green),
        ),
      );
    }

    final List<Widget> screens;
    final List<BottomNavigationBarItem> navItems;

    if (user == null) {
      // Tamu: Beranda & Masuk
      screens = [
        HomeScreen(
          onGoToLogin: () => setState(() => _selectedIndex = 1),
          onGoToRegister: _openRegister,
          onGoToAddProduct: () {},
          onOrderProduct: _openOrderCreate,
        ),
        LoginScreen(
          onLoginSuccess: _handleLoginSuccess,
          onGoToRegister: _openRegister,
        ),
      ];
      navItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Beranda',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.login_outlined),
          activeIcon: Icon(Icons.login),
          label: 'Masuk',
        ),
      ];
    } else {
      // Semua akun terdaftar memiliki 1 role tunggal: bisa membeli & berjualan
      screens = [
        HomeScreen(
          onGoToLogin: () {},
          onGoToRegister: () {},
          onGoToAddProduct: () => _openProductForm(),
          onOrderProduct: _openOrderCreate,
        ),
        DashboardScreen(
          onManageProducts: () => setState(() => _selectedIndex = 2),
          onViewOrders: () => setState(() => _selectedIndex = 3),
          onAddProduct: () => _openProductForm(),
          onManageUsers: user.isAdmin ? _openAdminUsers : null,
        ),
        MyProductsScreen(
          onAddProduct: () => _openProductForm(),
          onEditProduct: (product) =>
              _openProductForm(existingProduct: product),
        ),
        const OrdersScreen(),
      ];
      navItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Beranda',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_outlined),
          activeIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.inventory_2_outlined),
          activeIcon: Icon(Icons.inventory_2),
          label: 'Produk',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          activeIcon: Icon(Icons.receipt_long),
          label: 'Pesanan',
        ),
      ];
    }

    final safeIndex = _selectedIndex >= screens.length ? 0 : _selectedIndex;
    final showAddProductFab = user != null && safeIndex == 2;

    return Scaffold(
      appBar: MualNauliAppBar(
        user: user,
        onBrandTap: () => setState(() => _selectedIndex = 0),
        onLoginTap: user == null
            ? () => setState(() => _selectedIndex = 1)
            : null,
        onRegisterTap: user == null ? _openRegister : null,
        onProfileTap: user != null ? _openProfile : null,
      ),
      body: screens[safeIndex],
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: showAddProductFab
          ? FloatingActionButton.extended(
              onPressed: () => _openProductForm(),
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.ink,
              icon: const Icon(Icons.add),
              label: const Text(
                'Tambah produk',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: safeIndex,
        items: navItems,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
          if (index == 0) {
            context.read<ProductProvider>().loadCatalog();
          } else if (user != null) {
            if (index == 1) {
              context.read<ProductProvider>().loadDashboardCount(user);
              context.read<OrderProvider>().loadPendingCount(user);
            } else if (index == 2) {
              context.read<ProductProvider>().loadMyProducts(user);
            } else if (index == 3) {
              context.read<OrderProvider>().loadOrders(user);
            }
          }
        },
      ),
    );
  }
}
