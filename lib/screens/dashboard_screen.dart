import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onManageProducts;
  final VoidCallback onViewOrders;
  final VoidCallback onAddProduct;
  final VoidCallback? onManageUsers;

  const DashboardScreen({
    super.key,
    required this.onManageProducts,
    required this.onViewOrders,
    required this.onAddProduct,
    this.onManageUsers,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;
    await Future.wait([
      context.read<ProductProvider>().loadDashboardCount(user),
      context.read<OrderProvider>().loadPendingCount(user),
      if (user.isAdmin) auth.loadAdminUsers(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Silakan masuk terlebih dahulu untuk mengakses Dashboard.',
            textAlign: TextAlign.center,
            style: GoogleFonts.figtree(
              fontSize: 15,
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    final productCount = context.watch<ProductProvider>().totalProductsCount;
    final pendingCount = context.watch<OrderProvider>().pendingOrdersCount;
    final usersCount = auth.adminUsers.length;

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  user.isAdmin ? 'Dashboard Admin' : 'Dashboard',
                  style: GoogleFonts.bricolageGrotesque(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                if (user.isAdmin) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.flashFill,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Akses Penuh',
                      style: GoogleFonts.figtree(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.statusMenungguFg,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            RichText(
              text: TextSpan(
                style: GoogleFonts.figtree(
                  fontSize: 15.5,
                  color: AppColors.ink,
                ),
                children: [
                  const TextSpan(text: 'Selamat datang, '),
                  TextSpan(
                    text: user.nama,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _StatPanel(
              count: productCount,
              label: user.isAdmin ? 'Semua produk' : 'Produk saya',
              buttonLabel: 'Kelola produk',
              onPressed: widget.onManageProducts,
            ),
            const SizedBox(height: 16),
            _StatPanel(
              count: pendingCount,
              label: 'Pesanan menunggu',
              buttonLabel: 'Lihat pesanan',
              onPressed: widget.onViewOrders,
            ),
            if (user.isAdmin && widget.onManageUsers != null) ...[
              const SizedBox(height: 16),
              _StatPanel(
                count: usersCount,
                label: 'Akun pengguna terdaftar',
                buttonLabel: 'Pantau akun pengguna',
                onPressed: widget.onManageUsers!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatPanel extends StatelessWidget {
  final int count;
  final String label;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _StatPanel({
    required this.count,
    required this.label,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$count',
              style: GoogleFonts.bricolageGrotesque(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
                height: 1.05,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.figtree(
                fontSize: 15,
                color: AppColors.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onPressed,
              child: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}
