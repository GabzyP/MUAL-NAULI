import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/currency_utils.dart';
import '../data/models/order_model.dart';
import '../data/repositories/auth_repository.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final Map<int, String> _selectedStatuses = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    await context.read<OrderProvider>().loadOrders(user);
  }

  Future<void> _updateStatus(OrderModel order) async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null || (!user.isAdmin && order.penjualId != user.id)) return;

    final nextStatus = _selectedStatuses[order.id] ?? _defaultActionStatus(order);
    try {
      final changed = await context.read<OrderProvider>().updateOrderStatus(
            actor: user,
            orderId: order.id,
            newStatus: nextStatus,
          );
      if (!mounted) return;
      if (changed) {
        if (nextStatus == 'dibatalkan') {
          await context.read<ProductProvider>().loadCatalog();
          if (mounted) {
            await context.read<ProductProvider>().loadMyProducts(user);
          }
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('Status pesanan diperbarui dan stok dikembalikan.'),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Status pesanan diperbarui.')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pesanan tidak ditemukan atau tidak berubah.'),
          ),
        );
      }
    } on UnauthorizedException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  String _defaultActionStatus(OrderModel order) {
    if (order.status == 'diproses') return 'selesai';
    return 'diproses';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final orderProvider = context.watch<OrderProvider>();

    if (user == null) {
      return Center(
        child: Text(
          'Silakan masuk terlebih dahulu.',
          style: GoogleFonts.figtree(fontSize: 15, color: AppColors.muted),
        ),
      );
    }

    final orders = orderProvider.orders;

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Daftar pesanan',
              style: GoogleFonts.bricolageGrotesque(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 18),
            if (orderProvider.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.green),
                ),
              )
            else if (orders.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    'Belum ada pesanan.',
                    style: GoogleFonts.figtree(
                      fontSize: 15,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: orders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  final isCurrentBuyer = order.pembeliId == user.id;
                  final isCurrentSeller = order.penjualId == user.id;
                  final canSellerMutate =
                      (isCurrentSeller || user.isAdmin) && !order.isFinal;
                  final dropdownValue =
                      _selectedStatuses[order.id] ?? _defaultActionStatus(order);

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  order.produkNama,
                                  style: GoogleFonts.bricolageGrotesque(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              _StatusBadge(status: order.status),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (order.penjualNama.isNotEmpty) ...[
                            _OrderDetailRow(
                              label: 'Penjual',
                              value:
                                  '${order.penjualNama}${isCurrentSeller ? ' (Anda)' : ''}',
                            ),
                            const SizedBox(height: 4),
                          ],
                          _OrderDetailRow(
                            label: 'Pembeli',
                            value:
                                '${order.namaPembeli}${isCurrentBuyer ? ' (Anda)' : ''}',
                          ),
                          const SizedBox(height: 4),
                          _OrderDetailRow(
                            label: 'Jumlah',
                            value: '${order.jumlah} ${order.produkSatuan}',
                          ),
                          const SizedBox(height: 4),
                          _OrderDetailRow(
                            label: 'Total',
                            value: CurrencyUtils.rupiah(order.total),
                            valueColor: AppColors.green2,
                            isBold: true,
                          ),
                          if (canSellerMutate) ...[
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: dropdownValue,
                                    isDense: true,
                                    decoration: const InputDecoration(
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'diproses',
                                        child: Text('Diproses'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'selesai',
                                        child: Text('Selesai'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'dibatalkan',
                                        child: Text('Dibatalkan'),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() {
                                          _selectedStatuses[order.id] = val;
                                        });
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                OutlinedButton(
                                  onPressed: () => _updateStatus(order),
                                  child: const Text('Ubah'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _OrderDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  const _OrderDetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 78,
          child: Text(
            label,
            style: GoogleFonts.figtree(
              fontSize: 13.5,
              color: AppColors.muted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.figtree(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: valueColor ?? AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status) {
      case 'diproses':
        bg = AppColors.statusDiprosesBg;
        fg = AppColors.statusDiprosesFg;
      case 'selesai':
        bg = AppColors.statusSelesaiBg;
        fg = AppColors.statusSelesaiFg;
      case 'dibatalkan':
        bg = AppColors.statusBatalBg;
        fg = AppColors.statusBatalFg;
      case 'menunggu':
      default:
        bg = AppColors.statusMenungguBg;
        fg = AppColors.statusMenungguFg;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status,
        style: GoogleFonts.figtree(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
