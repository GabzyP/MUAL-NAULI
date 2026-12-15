import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/currency_utils.dart';
import '../core/widgets/mual_nauli_app_bar.dart';
import '../data/models/product_model.dart';
import '../data/repositories/auth_repository.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';

class OrderCreateScreen extends StatefulWidget {
  final ProductModel product;

  const OrderCreateScreen({super.key, required this.product});

  @override
  State<OrderCreateScreen> createState() => _OrderCreateScreenState();
}

class _OrderCreateScreenState extends State<OrderCreateScreen> {
  final TextEditingController _qtyController = TextEditingController(text: '1');
  late ProductModel _product;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshProduct());
  }

  Future<void> _refreshProduct() async {
    final fresh =
        await context.read<ProductProvider>().getProductById(_product.id);
    if (fresh != null && mounted) {
      setState(() {
        _product = fresh;
      });
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  int get _parsedQty => int.tryParse(_qtyController.text.trim()) ?? 0;

  double get _calculatedTotal =>
      _parsedQty > 0 ? _parsedQty * _product.harga : 0;

  Future<void> _submitOrder() async {
    FocusScope.of(context).unfocus();
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) {
      context.read<AuthProvider>().setFlash('Silakan masuk terlebih dahulu.');
      Navigator.of(context).pop('need_login');
      return;
    }

    final qty = _parsedQty;
    if (qty < 1 || qty > _product.stok) {
      setState(() {
        _errorMessage = 'Jumlah pesanan melebihi stok atau tidak valid.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await context.read<OrderProvider>().createOrder(
            buyer: user,
            productId: _product.id,
            jumlah: qty,
          );
      if (!mounted) return;
      await context.read<ProductProvider>().loadCatalog();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan berhasil dibuat.')),
      );
      Navigator.of(context).pop('created');
    } on ValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
      });
      await _refreshProduct();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Jumlah pesanan melebihi stok atau tidak valid.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: MualNauliAppBar(
        showBackButton: true,
        user: auth.currentUser,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 36),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Pesan ${_product.nama}',
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${CurrencyUtils.rupiah(_product.harga)} / ${_product.satuan} Â· Stok ${_product.stok}',
                      style: GoogleFonts.figtree(
                        fontSize: 15,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: AppColors.statusBatalBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.err.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: GoogleFonts.figtree(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.err,
                          ),
                        ),
                      ),
                    ],
                    Text(
                      'Jumlah (${_product.satuan})',
                      style: GoogleFonts.figtree(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _qtyController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      onChanged: (_) => setState(() {
                        _errorMessage = null;
                      }),
                      decoration: InputDecoration(
                        hintText: 'Minimal 1, maksimal ${_product.stok}',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: GoogleFonts.figtree(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                            ),
                          ),
                          Text(
                            CurrencyUtils.rupiah(_calculatedTotal),
                            style: GoogleFonts.figtree(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.green2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed:
                            (_isSubmitting || _product.stok <= 0) ? null : _submitOrder,
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Buat pesanan'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
