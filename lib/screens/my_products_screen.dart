import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/product_card.dart';
import '../data/models/product_model.dart';
import '../data/repositories/auth_repository.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';

class MyProductsScreen extends StatefulWidget {
  final VoidCallback onAddProduct;
  final void Function(ProductModel product) onEditProduct;

  const MyProductsScreen({
    super.key,
    required this.onAddProduct,
    required this.onEditProduct,
  });

  @override
  State<MyProductsScreen> createState() => _MyProductsScreenState();
}

class _MyProductsScreenState extends State<MyProductsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    await context.read<ProductProvider>().loadMyProducts(user);
  }

  Future<void> _confirmAndDelete(ProductModel product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Hapus produk ini?',
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          content: Text(
            'Produk "${product.nama}" akan dihapus dari katalog.',
            style: GoogleFonts.figtree(
              fontSize: 15,
              color: AppColors.ink,
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.err,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final user = context.read<AuthProvider>().currentUser;
    try {
      await context.read<ProductProvider>().deleteProduct(
            actor: user,
            productId: product.id,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk berhasil dihapus.')),
      );
    } on UnauthorizedException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus produk.')),
      );
    }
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
            'Silakan masuk terlebih dahulu untuk mengelola produk Anda.',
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

    final productProvider = context.watch<ProductProvider>();
    final products = productProvider.myProducts;

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  'Produk saya',
                  style: GoogleFonts.bricolageGrotesque(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                ElevatedButton(
                  onPressed: widget.onAddProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.ink,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  child: const Text('+ Tambah produk'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (productProvider.isLoadingMyProducts)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.green),
                ),
              )
            else if (products.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    'Belum ada produk. Tambahkan produk pertama Anda.',
                    textAlign: TextAlign.center,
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
                itemCount: products.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ProductCard(
                    product: product,
                    isAdminManageMode: true,
                    onEditTap: () => widget.onEditProduct(product),
                    onDeleteTap: () => _confirmAndDelete(product),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
